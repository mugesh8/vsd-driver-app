import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/excess_km_service.dart';

class ExcessKmPage extends StatefulWidget {
  const ExcessKmPage({super.key});

  @override
  State<ExcessKmPage> createState() => _ExcessKmPageState();
}

class _ExcessKmPageState extends State<ExcessKmPage> {
  final TextEditingController _startKmController = TextEditingController();
  final TextEditingController _endKmController = TextEditingController();
  final TextEditingController _vehicleNumberController =
      TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _filterType = 'Today';
  DateTime _filterDate = DateTime.now();

  final AuthService _authService = AuthService();
  final ExcessKmService _excessKmService = ExcessKmService();

  List<Map<String, dynamic>> _records = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  String _driverId = '';

  @override
  void initState() {
    super.initState();
    _loadDriverAndRecords();
  }

  Future<void> _loadDriverAndRecords() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final info = await _authService.getDriverInfo();
      final did = info['did'] ?? info['id'] ?? '';
      if (did.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _error = 'Driver not found. Please log in again.';
        });
        return;
      }
      if (!mounted) return;
      setState(() => _driverId = did);

      final profileResult = await _authService.getProfile(did);
      if (mounted &&
          profileResult['success'] == true &&
          profileResult['data'] != null) {
        final responseData = profileResult['data'] as Map<String, dynamic>;
        final p = responseData['data'] ?? responseData;
        final vehicleNumber = p['vehicle_number']?.toString().trim() ?? '';
        if (vehicleNumber.isNotEmpty) {
          _vehicleNumberController.text = vehicleNumber;
        }
      }

      await _loadRecords();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Failed to load driver info: $e';
      });
    }
  }

  Future<void> _loadRecords() async {
    if (_driverId.isEmpty) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await _excessKmService.getExcessKMsByDriverId(_driverId);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        final list = result['data'] as List<dynamic>? ?? [];
        _records = list.map((e) => _normalizeRecord(e)).toList();
        _error = null;
      } else {
        _error =
            result['message'] as String? ?? 'Failed to load excess KM records';
      }
    });
  }

  Map<String, dynamic> _normalizeRecord(dynamic e) {
    final map = e is Map<String, dynamic> ? e : <String, dynamic>{};
    double _asDouble(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) {
        return double.tryParse(value) ?? 0.0;
      }
      return 0.0;
    }

    final startKm = _asDouble(map['start_km'] ?? map['startKm'] ?? 0);
    final endKm = _asDouble(map['end_km'] ?? map['endKm'] ?? 0);
    final excessKm = _asDouble(
      map['excess_km'] ?? map['excessKm'] ?? (endKm - startKm),
    );
    final date = map['date'] ?? map['record_date'] ?? map['created_at'] ?? '';
    final dateStr = date is String
        ? date.split('T').first
        : DateTime.now().toString().split(' ')[0];
    return {
      'id': map['id'],
      'date': dateStr,
      'vehicleNumber':
          map['vehicle_number']?.toString() ?? map['vehicleNumber'] ?? '',
      'startKm': startKm,
      'endKm': endKm,
      'excessKm': excessKm,
      'type': 'calculated',
    };
  }

  Future<void> _addCalculatedExcessKm() async {
    if (_startKmController.text.isEmpty ||
        _endKmController.text.isEmpty ||
        _vehicleNumberController.text.isEmpty)
      return;
    final startKm = double.tryParse(_startKmController.text);
    final endKm = double.tryParse(_endKmController.text);
    if (startKm == null || endKm == null) return;

    setState(() => _isSaving = true);
    final dateStr = _selectedDate.toIso8601String().split('T')[0];
    final result = await _excessKmService.createExcessKM(
      date: dateStr,
      startKm: startKm,
      endKm: endKm,
      driverId: _driverId.isEmpty ? null : _driverId,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (result['success'] == true) {
      _startKmController.clear();
      _endKmController.clear();
      setState(() => _selectedDate = DateTime.now());
      await _loadRecords();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Excess KM added successfully!'),
          backgroundColor: Color(0xFF00A86B),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Failed to add record',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  List<Map<String, dynamic>> _getFilteredRecords() {
    if (_filterType == 'Today') {
      final today = DateTime.now().toString().split(' ')[0];
      return _records.where((r) => r['date'] == today).toList();
    } else if (_filterType == 'Weekly') {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final endOfWeek = startOfWeek.add(Duration(days: 6));
      return _records.where((r) {
        final date = DateTime.parse(r['date']);
        return date.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
            date.isBefore(endOfWeek.add(Duration(days: 1)));
      }).toList();
    } else {
      final dateStr = _filterDate.toString().split(' ')[0];
      return _records.where((r) => r['date'] == dateStr).toList();
    }
  }

  Future<void> _selectDate(int type) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: type == 0 ? _selectedDate : _filterDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (type == 0) {
          _selectedDate = picked;
        } else {
          _filterDate = picked;
        }
      });
    }
  }

  @override
  void dispose() {
    _startKmController.dispose();
    _endKmController.dispose();
    _vehicleNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: RefreshIndicator(
        onRefresh: _loadRecords,
        color: const Color(0xFF00A86B),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          child: _buildStartEndKmForm(isDarkMode),
        ),
      ),
    );
  }

  Widget _buildStartEndKmForm(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_error != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                  ),
                ),
                TextButton(
                  onPressed: () => _loadRecords(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ],
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => _selectDate(0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? const Color(0xFF2A2A2A)
                        : Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDate.toString().split(' ')[0],
                        style: TextStyle(
                          fontSize: 16,
                          color: isDarkMode
                              ? Colors.white
                              : const Color(0xFF1A1A1A),
                        ),
                      ),
                      Icon(
                        Icons.calendar_today,
                        size: 20,
                        color: Color(0xFF00A86B),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _vehicleNumberController,
                decoration: InputDecoration(
                  labelText: 'Vehicle Number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDarkMode
                      ? const Color(0xFF2A2A2A)
                      : Colors.grey[50],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _startKmController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Start Kilometer',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDarkMode
                      ? const Color(0xFF2A2A2A)
                      : Colors.grey[50],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _endKmController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'End Kilometer',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDarkMode
                      ? const Color(0xFF2A2A2A)
                      : Colors.grey[50],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _addCalculatedExcessKm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF00A86B),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Submit',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Excess KM History',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFF00A86B).withOpacity(0.3)),
                ),
                child: DropdownButton<String>(
                  value: _filterType,
                  isExpanded: true,
                  underline: Container(),
                  items: ['Today', 'Weekly', 'Date'].map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(
                        type,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF00A86B),
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _filterType = value!;
                    });
                  },
                ),
              ),
            ),
            if (_filterType == 'Date') ...[
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () => _selectDate(1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF1E1E1E)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Color(0xFF00A86B).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _filterDate.toString().split(' ')[0],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF00A86B),
                          ),
                        ),
                        Icon(
                          Icons.calendar_today,
                          size: 18,
                          color: Color(0xFF00A86B),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        if (_getFilteredRecords().isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No records yet. Pull down to refresh.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.white54 : Colors.grey[600],
                ),
              ),
            ),
          )
        else
          ..._getFilteredRecords().map(
            (record) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record['date'],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        record['vehicleNumber'],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Excess Kilometer',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDarkMode
                              ? Colors.white
                              : const Color(0xFF1A1A1A),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${record['excessKm']} km',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF00A86B),
                        ),
                      ),
                      if (record['type'] == 'calculated') ...[
                        const SizedBox(height: 4),
                        Text(
                          '${record['startKm']} → ${record['endKm']}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDarkMode
                                ? Colors.white70
                                : Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
