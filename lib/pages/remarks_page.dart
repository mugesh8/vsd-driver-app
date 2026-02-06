import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/remark_service.dart';

class RemarksPage extends StatefulWidget {
  const RemarksPage({super.key});

  @override
  State<RemarksPage> createState() => _RemarksPageState();
}

class _RemarksPageState extends State<RemarksPage> {
  final TextEditingController _remarkController = TextEditingController();
  final TextEditingController _vehicleNumberController =
      TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String _filterType = 'Today';
  DateTime _filterDate = DateTime.now();

  final AuthService _authService = AuthService();
  final RemarkService _remarkService = RemarkService();

  List<Map<String, dynamic>> _remarks = [];
  bool _isLoading = true;
  String? _error;
  /// Driver numeric id (did) - use for remarks API.
  String _driverDid = '';
  /// Driver code (e.g. DRV-...) - use for create remark.
  String _driverId = '';
  /// Vehicle number from profile, shown and pre-filled.
  String _profileVehicleNumber = '';

  @override
  void initState() {
    super.initState();
    _loadDriverAndRemarks();
  }

  Future<void> _loadDriverAndRemarks() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final info = await _authService.getDriverInfo();
      final driverCode = info['id']?.toString().trim() ?? '';
      final did = info['did']?.toString().trim() ?? '';
      if (driverCode.isEmpty && did.isEmpty) {
        setState(() {
          _isLoading = false;
          _error = 'Driver not found. Please log in again.';
        });
        return;
      }
      _driverId = driverCode.isNotEmpty ? driverCode : did;
      _driverDid = did.isNotEmpty ? did : driverCode;

      // Load profile for vehicle number (show and pre-fill). API may return { data: { vehicle_number, ... } } or flat.
      try {
        Map<String, dynamic>? profileData;
        final profileRes = await _authService.getProfile(_driverDid);
        if (profileRes['success'] == true && profileRes['data'] != null) {
          profileData = profileRes['data'] as Map<String, dynamic>?;
        }
        if (profileData != null) {
          final p = profileData['data'] ?? profileData;
          final vn = p['vehicle_number'] ?? p['vehicle_number_number'] ?? p['vehicle_no'] ?? p['vehicleNumber'];
          _profileVehicleNumber = (vn?.toString().trim() ?? '');
        }
        if (_profileVehicleNumber.isEmpty && _driverDid != _driverId) {
          final fallback = await _authService.getProfile(_driverId);
          if (fallback['success'] == true && fallback['data'] != null) {
            final raw = fallback['data'] as Map<String, dynamic>;
            final p = raw['data'] ?? raw;
            final vn = p['vehicle_number'] ?? p['vehicle_number_number'] ?? p['vehicle_no'] ?? p['vehicleNumber'];
            _profileVehicleNumber = (vn?.toString().trim() ?? '');
          }
        }
        if (_profileVehicleNumber.isNotEmpty) {
          _vehicleNumberController.text = _profileVehicleNumber;
        }
      } catch (_) {}

      // Try driver-scoped route first (GET /api/v1/driver/:did/remarks) - uses driver auth, not admin.
      var result = await _remarkService.getRemarksFromDriverPath(_driverDid);
      if (result['success'] != true && _driverDid != _driverId) {
        result = await _remarkService.getRemarksFromDriverPath(_driverId);
      }
      if (result['success'] != true) {
        result = await _remarkService.getRemarksFromDriverBase(_driverDid);
      }
      if (result['success'] != true && _driverDid != _driverId) {
        result = await _remarkService.getRemarksFromDriverBase(_driverId);
      }
      if (result['success'] != true) {
        result = await _remarkService.getRemarksByDriverId(_driverDid);
      }
      if (result['success'] != true && _driverDid != _driverId) {
        result = await _remarkService.getRemarksByDriverId(_driverId);
      }
      if (result['success'] != true) {
        result = await _remarkService.getRemarksByDriverId(_driverDid, usePluralBase: true);
      }
      if (result['success'] != true && _driverDid != _driverId) {
        result = await _remarkService.getRemarksByDriverId(_driverId, usePluralBase: true);
      }
      if (!mounted) return;
      if (result['success'] == true) {
        final list = (result['data'] as List?) ?? [];
        _remarks = list
            .whereType<Map>()
            .map<Map<String, dynamic>>((e) => _normalizeRemark(e))
            .toList();
        _error = null;
      } else {
        _remarks = [];
        final msg = result['message']?.toString() ?? '';
        final m = msg.toLowerCase();
        final apiUnavailable = m.contains('admin not found') ||
            m.contains('invalid token') ||
            m.contains('driver not found') ||
            m.contains('endpoint not found') ||
            m.contains('check api base url') ||
            m.contains('error page');
        if (!apiUnavailable && msg.isNotEmpty) {
          _error = msg;
        } else {
          _error = null;
        }
      }
      _isLoading = false;
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      _remarks = [];
      _error = null;
      _isLoading = false;
      setState(() {});
    }
  }

  Map<String, dynamic> _normalizeRemark(Map raw) {
    final map = Map<String, dynamic>.from(raw);
    final date = map['date'] ?? map['remark_date'] ?? map['created_at'] ?? '';
    String dateStr;
    if (date is String && date.isNotEmpty) {
      dateStr = date.split('T').first.split(' ').first;
    } else {
      dateStr = DateTime.now().toString().split(' ')[0];
    }
    return {
      'date': dateStr,
      'vehicleNumber':
          map['vehicle_number']?.toString() ?? map['vehicleNumber'] ?? '',
      'remark': map['remark']?.toString() ??
          map['remarks']?.toString() ??
          map['message']?.toString() ??
          '',
    };
  }

  Future<void> _addRemark() async {
    if (_remarkController.text.isEmpty ||
        _vehicleNumberController.text.isEmpty)
      return;
    // Backend expects driver_id = Driver primary key (did), not driver code
    final driverIdForApi = _driverDid.isNotEmpty ? _driverDid : _driverId;
    if (driverIdForApi.isEmpty) return;

    final dateStr = _selectedDate.toIso8601String().split('T')[0];
    final result = await _remarkService.createRemark(
      date: dateStr,
      vehicleNumber: _vehicleNumberController.text.trim(),
      remark: _remarkController.text.trim(),
      driverId: driverIdForApi,
    );

    if (!mounted) return;

    if (result['success'] == true) {
      final dateStr = _selectedDate.toIso8601String().split('T')[0];
      final newRemark = {
        'date': dateStr,
        'vehicleNumber': _vehicleNumberController.text.trim(),
        'remark': _remarkController.text.trim(),
      };
      _remarks.insert(0, newRemark);
      _remarkController.clear();
      _vehicleNumberController.text = _profileVehicleNumber;
      setState(() => _selectedDate = DateTime.now());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Remark added successfully!'),
          backgroundColor: Color(0xFF00A86B),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Failed to add remark',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  List<Map<String, dynamic>> _getFilteredRemarks() {
    if (_filterType == 'Today') {
      final today = DateTime.now().toString().split(' ')[0];
      return _remarks.where((r) => r['date'] == today).toList();
    } else if (_filterType == 'Weekly') {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final endOfWeek = startOfWeek.add(Duration(days: 6));
      return _remarks.where((r) {
        final date = DateTime.parse(r['date']);
        return date.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
            date.isBefore(endOfWeek.add(Duration(days: 1)));
      }).toList();
    } else {
      final dateStr = _filterDate.toString().split(' ')[0];
      return _remarks.where((r) => r['date'] == dateStr).toList();
    }
  }

  Future<void> _selectDate(bool isForForm) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isForForm ? _selectedDate : _filterDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isForForm) {
          _selectedDate = picked;
        } else {
          _filterDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF121212)
          : const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDarkMode ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Remarks',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
      ),
      body: _isLoading && _remarks.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: Color(0xFF00A86B)),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF1E1E1E)
                          : Colors.white,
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
                        Text(
                          'Add Remark',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDarkMode
                                ? Colors.white
                                : const Color(0xFF1A1A1A),
                          ),
                        ),
                        if (_profileVehicleNumber.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(
                                Icons.directions_car,
                                size: 20,
                                color: Color(0xFF00A86B),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Your vehicle: $_profileVehicleNumber',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isDarkMode
                                      ? Colors.white70
                                      : const Color(0xFF1A1A1A),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () => _selectDate(true),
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
                              border: Border.all(
                                color: Colors.grey.withOpacity(0.3),
                              ),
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
                          controller: _remarkController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            labelText: 'Enter Remark',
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
                            onPressed: _addRemark,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF00A86B),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Submit Remark',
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
                    'Remarks History',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: isDarkMode
                          ? Colors.white
                          : const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: isDarkMode
                                ? const Color(0xFF1E1E1E)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Color(0xFF00A86B).withOpacity(0.3),
                            ),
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
                            onTap: () => _selectDate(false),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _loadDriverAndRemarks,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  if (_getFilteredRemarks().isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'No remarks yet.',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode
                                    ? Colors.white54
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _loadDriverAndRemarks,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._getFilteredRemarks().map(
                      (remark) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDarkMode
                              ? const Color(0xFF1E1E1E)
                              : Colors.white,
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
                            Text(
                              remark['date'],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              remark['vehicleNumber'],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              remark['remark'],
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: isDarkMode
                                    ? Colors.white
                                    : const Color(0xFF1A1A1A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
