import 'package:flutter/material.dart';
import 'dart:convert';
import '../services/auth_service.dart';
import '../services/order_service.dart';
import 'airport_information_page.dart';

class AirportOrdersPage extends StatefulWidget {
  const AirportOrdersPage({super.key});

  @override
  State<AirportOrdersPage> createState() => _AirportOrdersPageState();
}

class _AirportOrdersPageState extends State<AirportOrdersPage> {
  List<Map<String, dynamic>> _assignedOrders = [];
  bool _isLoading = true;
  String? _error;
  final OrderService _orderService = OrderService();

  @override
  void initState() {
    super.initState();
    _loadBoxOrders();
  }

  /// Load Line Airport (box) orders for this driver by mirroring the React logic:
  /// - GET all orders
  /// - For each order, GET its order assignment
  /// - Parse stage3_summary_data and filter driverAssignments for this driver
  Future<void> _loadBoxOrders() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });
      final auth = AuthService();
      final info = await auth.getDriverInfo();
      final did = (info['did'] ?? '').toString();
      if (did.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _error = 'Driver not found. Please log in again.';
        });
        return;
      }

      // 1) Fetch all orders
      final allOrders = await _orderService.getAllOrders();

      final List<Map<String, dynamic>> results = [];

      // 2) For each order, fetch its assignment and extract airport deliveries for this driver
      for (final o in allOrders) {
        if (o is! Map<String, dynamic>) continue;
        final oid = o['oid']?.toString() ?? o['order_id']?.toString();
        if (oid == null || oid.isEmpty) continue;

        final assignment = await _orderService.getOrderAssignment(oid);
        if (assignment == null) continue;

        dynamic stage3 = assignment['stage3_summary_data'];
        if (stage3 == null) continue;
        if (stage3 is String) {
          try {
            stage3 = jsonDecode(stage3);
          } catch (_) {
            continue;
          }
        }
        if (stage3 is! Map<String, dynamic>) continue;

        final driverAssignments = stage3['driverAssignments'];
        if (driverAssignments is! List) continue;

        for (final da in driverAssignments) {
          if (da is! Map<String, dynamic>) continue;
          final driverStr = (da['driver'] ?? '').toString();
          final idStr = did;

          bool matches = false;
          if (driverStr == idStr) {
            matches = true;
          } else if (driverStr.contains(' - ')) {
            final parts = driverStr.split(' - ');
            final extractedId = parts.isNotEmpty ? parts.last : '';
            if (extractedId == idStr) matches = true;
          } else if (driverStr.contains(idStr)) {
            matches = true;
          }

          if (!matches) continue;

          final assignments = da['assignments'];
          if (assignments is! List) continue;

          for (var i = 0; i < assignments.length; i++) {
            final a = assignments[i];
            if (a is! Map<String, dynamic>) continue;
            final airportName = a['airportName'];
            final airportLocation = a['airportLocation'];
            if (airportName == null || airportLocation == null) continue;

            // Build a flattened record similar to React's transformedOrders
            results.add({
              'order_id': oid,
              'status': a['status'] ?? 'Assigned',
              'fromTitle': 'Warehouse',
              'fromLocation': 'Packing Center',
              'toTitle': airportName,
              'toLocation': airportLocation,
              'itemName': a['product'] ?? 'Items',
              'weight': a['noOfPkgs'] ?? 0,
              'grossWeight': a['grossWeight'],
              'labour': a['labour'],
              'ct': a['ct'],
              'noOfPkgs': a['noOfPkgs'],
            });
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _assignedOrders = results;
        if (_assignedOrders.isEmpty) {
          _error = null;
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Failed to load orders: $e';
        });
      }
    }
  }

  Map<String, dynamic> _stageData(Map<String, dynamic> order) {
    Map<String, dynamic> _parseStage(dynamic value) {
      if (value is Map<String, dynamic>) return value;
      if (value is String && value.isNotEmpty) {
        try {
          final decoded = jsonDecode(value);
          if (decoded is Map<String, dynamic>) {
            return decoded;
          }
        } catch (_) {
          // ignore parse errors and fall through
        }
      }
      return <String, dynamic>{};
    }

    return _parseStage(order['stage3_summary_data']) ??
        _parseStage(order['stage3_assignment']) ??
        _parseStage(order['stage1_summary_data']);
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
          'Line Airport',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00A86B)),
            )
          : _error != null
          ? _buildErrorState(isDarkMode)
          : _assignedOrders.isEmpty
          ? _buildEmptyState(isDarkMode)
          : RefreshIndicator(
              onRefresh: _loadBoxOrders,
              color: const Color(0xFF00A86B),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _assignedOrders.length,
                itemBuilder: (context, index) {
                  final order = _assignedOrders[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildOrderCardFromApi(context, order),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildErrorState(bool isDarkMode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: isDarkMode ? Colors.white70 : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _loadBoxOrders,
              icon: const Icon(Icons.refresh, color: Color(0xFF00A86B)),
              label: const Text(
                'Retry',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF00A86B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.flight, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No Box Orders Assigned',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You have no Line Airport (box) orders assigned at the moment.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.white54 : Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCardFromApi(
    BuildContext context,
    Map<String, dynamic> order,
  ) {
    final stage = _stageData(order);
    final status = (order['status'] ?? 'Pending').toString();
    final orderId = order['order_id'] ?? order['id'] ?? 'N/A';

    Color statusColor = const Color(0xFFFFB300);
    Color statusBgColor = const Color(0xFFFFF4E0);
    if (status.toLowerCase() == 'in_transit') {
      statusColor = const Color(0xFF4A90E2);
      statusBgColor = const Color(0xFFE3F2FD);
    } else if (status.toLowerCase() == 'completed') {
      statusColor = const Color(0xFF00A86B);
      statusBgColor = const Color(0xFFE0F7F0);
    }

    final fromTitle =
        order['fromTitle'] ??
        stage['pickup_location'] ??
        stage['from_location'] ??
        'N/A';
    final fromLocation =
        order['fromLocation'] ??
        stage['pickup_address'] ??
        stage['from_address'] ??
        '';
    final toTitle =
        order['toTitle'] ??
        stage['delivery_location'] ??
        stage['to_location'] ??
        'Airport';
    final toLocation =
        order['toLocation'] ??
        stage['delivery_address'] ??
        stage['to_address'] ??
        '';
    final itemName = order['itemName'] ?? stage['item_name'] ?? 'Items';
    final weight =
        order['weight'] ?? stage['weight'] ?? stage['quantity'] ?? 'N/A';

    return _buildOrderCard(
      context,
      orderId: orderId.toString(),
      status: status.replaceAll('_', ' '),
      statusColor: statusColor,
      statusBgColor: statusBgColor,
      fromTitle: fromTitle.toString(),
      fromLocation: fromLocation.toString(),
      toTitle: toTitle.toString(),
      toLocation: toLocation.toString(),
      itemIcon: '📦',
      itemName: itemName.toString(),
      itemWeight: '$weight kg',
      isCompleted: status.toLowerCase() == 'completed',
    );
  }

  Widget _buildOrderCard(
    BuildContext context, {
    required String orderId,
    required String status,
    required Color statusColor,
    required Color statusBgColor,
    required String fromTitle,
    required String fromLocation,
    required String toTitle,
    required String toLocation,
    required String itemIcon,
    required String itemName,
    required String itemWeight,
    bool isCompleted = false,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
              Text(
                'Order #$orderId',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF00A86B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: Color(0xFF00A86B),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 2,
                    height: 40,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: CustomPaint(
                      painter: DottedLinePainter(color: Color(0xFF00A86B)),
                    ),
                  ),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: Color(0xFF00A86B),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'From: $fromTitle',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDarkMode
                            ? Colors.white
                            : const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fromLocation,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'To: $toTitle',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isDarkMode
                            ? Colors.white
                            : const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      toLocation,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Color(0xFF00A86B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AirportInformationPage(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      child: Text(
                        'View',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(itemIcon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$itemName - $itemWeight',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.white70 : Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DottedLinePainter extends CustomPainter {
  final Color color;

  DottedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const dashHeight = 4.0;
    const dashSpace = 4.0;
    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
