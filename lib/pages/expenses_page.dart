import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/fuel_expense_service.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  final TextEditingController _unitPriceController = TextEditingController();
  final TextEditingController _litreController = TextEditingController();
  final TextEditingController _vehicleNumberController =
      TextEditingController();
  String _selectedFuelType = 'Petrol';
  String _selectedBunkName = 'Indian Oil Petroleum';
  double _totalAmount = 0.0;
  String _filterType = 'Daily';
  DateTime _selectedDate = DateTime.now();
  DateTime _formDate = DateTime.now();

  final AuthService _authService = AuthService();
  final FuelExpenseService _fuelExpenseService = FuelExpenseService();

  List<Map<String, dynamic>> _expenses = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  String _driverId = '';

  @override
  void initState() {
    super.initState();
    _loadDriverAndExpenses();
  }

  Future<void> _loadDriverAndExpenses() async {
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
      // Use internal numeric driver ID for APIs; driverCode is only for display.
      setState(() => _driverId = did);

      // Fetch profile to pre-fill vehicle number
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

      await _loadExpenses();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Failed to load driver info: $e';
      });
    }
  }

  Future<void> _loadExpenses() async {
    if (_driverId.isEmpty) return;
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });
      final result = await _fuelExpenseService.getFuelExpensesByDriverId(
        _driverId,
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (result['success'] == true) {
          final list = result['data'] as List<dynamic>? ?? [];
          _expenses = list.map((e) => _normalizeExpense(e)).toList();
          _error = null;
        } else {
          _error = result['message'] as String? ?? 'Failed to load expenses';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Failed to load expenses: $e';
      });
    }
  }

  /// Normalize API response (snake_case or camelCase) to local map for UI.
  Map<String, dynamic> _normalizeExpense(dynamic e) {
    final map = e is Map<String, dynamic> ? e : <String, dynamic>{};
    double _asDouble(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) {
        return double.tryParse(value) ?? 0.0;
      }
      return 0.0;
    }

    final unitPrice = _asDouble(map['unit_price'] ?? map['unitPrice'] ?? 0.0);
    final litre = _asDouble(map['litre'] ?? map['liters'] ?? 0.0);
    final total = _asDouble(
      map['total_amount'] ?? map['totalAmount'] ?? (unitPrice * litre),
    );
    return {
      'id': map['id'],
      'date': map['date'] ?? map['expense_date'] ?? '',
      'fuelType': map['fuel_type'] ?? map['fuelType'] ?? 'Petrol',
      'bunkName': map['bunk_name'] ?? map['bunkName'] ?? '',
      'vehicleNumber': map['vehicle_number'] ?? map['vehicleNumber'] ?? '',
      'unitPrice': unitPrice,
      'litre': litre,
      'totalAmount': total,
    };
  }

  void _calculateTotal() {
    final unitPrice = double.tryParse(_unitPriceController.text) ?? 0.0;
    final litre = double.tryParse(_litreController.text) ?? 0.0;
    setState(() {
      _totalAmount = unitPrice * litre;
    });
  }

  Future<void> _addExpense() async {
    if (_unitPriceController.text.isEmpty ||
        _litreController.text.isEmpty ||
        _vehicleNumberController.text.isEmpty)
      return;

    setState(() => _isSaving = true);
    final dateStr = _formDate.toIso8601String().split('T')[0];
    final unitPrice = double.tryParse(_unitPriceController.text) ?? 0.0;
    final litre = double.tryParse(_litreController.text) ?? 0.0;

    final result = await _fuelExpenseService.createFuelExpense(
      date: dateStr,
      fuelType: _selectedFuelType,
      bunkName: _selectedBunkName,
      vehicleNumber: _vehicleNumberController.text.trim(),
      unitPrice: unitPrice,
      litre: litre,
      totalAmount: _totalAmount,
      driverId: _driverId,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (result['success'] == true) {
      _unitPriceController.clear();
      _litreController.clear();
      _vehicleNumberController.clear();
      setState(() {
        _totalAmount = 0.0;
        _formDate = DateTime.now();
      });
      await _loadExpenses();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expense added successfully!'),
          backgroundColor: Color(0xFF00A86B),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result['message']?.toString() ?? 'Failed to add expense',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  List<Map<String, dynamic>> _getFilteredExpenses() {
    if (_filterType == 'Daily') {
      final dateStr = _selectedDate.toString().split(' ')[0];
      return _expenses.where((e) => e['date'] == dateStr).toList();
    } else if (_filterType == 'Weekly') {
      final startOfWeek = _selectedDate.subtract(
        Duration(days: _selectedDate.weekday - 1),
      );
      final endOfWeek = startOfWeek.add(Duration(days: 6));
      return _expenses.where((e) {
        final expenseDate = DateTime.parse(e['date']);
        return expenseDate.isAfter(startOfWeek.subtract(Duration(days: 1))) &&
            expenseDate.isBefore(endOfWeek.add(Duration(days: 1)));
      }).toList();
    }
    return _expenses;
  }

  Future<void> _selectDate(bool isForForm) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isForForm ? _formDate : _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isForForm) {
          _formDate = picked;
        } else {
          _selectedDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return RefreshIndicator(
      onRefresh: _loadExpenses,
      color: const Color(0xFF00A86B),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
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
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red, fontSize: 14),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _loadExpenses(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ],
            // Add Expense Form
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
                  Text(
                    'Add Fuel Expense',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: isDarkMode
                          ? Colors.white
                          : const Color(0xFF1A1A1A),
                    ),
                  ),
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
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formDate.toString().split(' ')[0],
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
                  DropdownButtonFormField<String>(
                    value: _selectedFuelType,
                    decoration: InputDecoration(
                      labelText: 'Fuel Type',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDarkMode
                          ? const Color(0xFF2A2A2A)
                          : Colors.grey[50],
                    ),
                    items: ['Petrol', 'Diesel'].map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedFuelType = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedBunkName,
                    decoration: InputDecoration(
                      labelText: 'Petrol Bunk Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDarkMode
                          ? const Color(0xFF2A2A2A)
                          : Colors.grey[50],
                    ),
                    items: ['Indian Oil Petroleum', 'Bharat Petroleum'].map((
                      bunk,
                    ) {
                      return DropdownMenuItem(value: bunk, child: Text(bunk));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBunkName = value!;
                      });
                    },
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
                    controller: _unitPriceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Unit Price (₹)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDarkMode
                          ? const Color(0xFF2A2A2A)
                          : Colors.grey[50],
                    ),
                    onChanged: (_) => _calculateTotal(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _litreController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Total Litre',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: isDarkMode
                          ? const Color(0xFF2A2A2A)
                          : Colors.grey[50],
                    ),
                    onChanged: (_) => _calculateTotal(),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color(0xFF00A86B).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Amount:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDarkMode
                                ? Colors.white
                                : const Color(0xFF1A1A1A),
                          ),
                        ),
                        Text(
                          '₹${_totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF00A86B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _addExpense,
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
                              'Add Expense',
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

            // Filter Section
            Text(
              'Expense History',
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
                      items: ['Daily', 'Weekly'].map((type) {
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _filterType == 'Daily'
                                ? _selectedDate.toString().split(' ')[0]
                                : 'Week of ${_selectedDate.toString().split(' ')[0]}',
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
            ),
            const SizedBox(height: 16),

            // Expenses List
            if (_getFilteredExpenses().isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No expenses yet. Pull down to refresh.',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDarkMode ? Colors.white54 : Colors.grey[600],
                    ),
                  ),
                ),
              )
            else
              ..._getFilteredExpenses().map(
                (expense) => _buildExpenseCard(context, isDarkMode, expense),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseCard(
    BuildContext context,
    bool isDarkMode,
    Map<String, dynamic> expense,
  ) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                expense['date'],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Color(0xFF00A86B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  expense['fuelType'],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF00A86B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            expense['vehicleNumber'],
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            expense['bunkName'],
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${expense['unitPrice']} × ${expense['litre']} L',
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
              Text(
                '₹${expense['totalAmount'].toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF00A86B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
