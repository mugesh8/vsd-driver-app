import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'collection_information_page.dart';
import 'airport_information_page.dart';

class OrdersPage extends StatefulWidget {
  final String? filterType;
  const OrdersPage({super.key, this.filterType});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AuthService _authService = AuthService();

  List<Map<String, dynamic>> _assignedOrders = [];
  List<Map<String, dynamic>> _completedOrders = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final content = Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: Color(0xFF00A86B),
              borderRadius: BorderRadius.circular(16),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: isDarkMode
                ? Colors.white70
                : Colors.grey[600],
            labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            tabs: [
              Tab(text: 'Assigned Orders'),
              Tab(text: 'Completed Orders'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildAssignedOrders(context, isDarkMode),
              _buildCompletedOrders(context, isDarkMode),
            ],
          ),
        ),
      ],
    );

    // If filterType is provided, wrap in Scaffold (standalone page)
    if (widget.filterType != null) {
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
            widget.filterType == 'Local Pickup'
                ? 'Local Pickups'
                : 'Line Airport',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
            ),
          ),
        ),
        body: content,
      );
    }

    // Otherwise return content directly (used in main screen)
    return content;
  }

  Widget _buildAssignedOrders(BuildContext context, bool isDarkMode) {
    final showLocalPickup =
        widget.filterType == null || widget.filterType == 'Local Pickup';
    final showLineAirport =
        widget.filterType == null || widget.filterType == 'Line Airport';

    if (_isLoading && _assignedOrders.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(color: Color(0xFF00A86B)),
        ),
      );
    }

    final localOrders = _assignedOrders
        .where(_isLocalOrder)
        .toList(growable: false);
    final airportOrders = _assignedOrders
        .where(_isAirportOrder)
        .toList(growable: false);
    final hasAnyAssigned = _assignedOrders.isNotEmpty;
    final showAllWithoutFilter =
        hasAnyAssigned && localOrders.isEmpty && airportOrders.isEmpty;

    if (_error != null && _assignedOrders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 40, color: Colors.red[300]),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.white70 : Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _loadOrders,
                child: const Text(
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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (showAllWithoutFilter) ...[
          for (final order in _assignedOrders) ...[
            _buildOrderCardFromOrder(
              context,
              order: order,
              isLocalPickup: !_isAirportOrder(order),
            ),
            const SizedBox(height: 16),
          ],
        ] else ...[
          if (showLocalPickup && localOrders.isNotEmpty) ...[
            for (final order in localOrders) ...[
              _buildOrderCardFromOrder(
                context,
                order: order,
                isLocalPickup: true,
              ),
              const SizedBox(height: 16),
            ],
          ],
          if (showLineAirport && airportOrders.isNotEmpty) ...[
            for (final order in airportOrders) ...[
              _buildOrderCardFromOrder(
                context,
                order: order,
                isLocalPickup: false,
              ),
              const SizedBox(height: 16),
            ],
          ],
        ],
        if (!hasAnyAssigned)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No assigned orders yet. Pull down to refresh.',
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.white54 : Colors.grey[600],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCompletedOrders(BuildContext context, bool isDarkMode) {
    if (_isLoading && _completedOrders.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(color: Color(0xFF00A86B)),
        ),
      );
    }

    final completed = _completedOrders;

    if (_error != null && completed.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 40, color: Colors.red[300]),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode ? Colors.white70 : Colors.grey[700],
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _loadOrders,
                child: const Text(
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

    if (completed.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            'No completed orders yet.',
            style: TextStyle(
              fontSize: 14,
              color: isDarkMode ? Colors.white54 : Colors.grey[600],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: completed.length,
      itemBuilder: (context, index) {
        final order = completed[index];
        final isLocal = _isLocalOrder(order);
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildOrderCardFromOrder(
            context,
            order: order,
            isLocalPickup: isLocal,
          ),
        );
      },
    );
  }

  Future<void> _loadOrders() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });
      final info = await _authService.getDriverInfo();
      final driverId = info['did'] ?? info['id'] ?? '';
      if (driverId.isEmpty) {
        setState(() {
          _isLoading = false;
          _error = 'Driver not found. Please log in again.';
        });
        return;
      }

      final result = await _authService.getOrdersByDriverId(driverId);
      if (!mounted) return;
      if (result['success'] == true && result['data'] != null) {
        final list = List<Map<String, dynamic>>.from(result['data'] as List);
        final assigned = <Map<String, dynamic>>[];
        final completed = <Map<String, dynamic>>[];
        for (final o in list) {
          final status = (o['status'] ?? '').toString().toLowerCase();
          if (status == 'completed' || status == 'delivered') {
            completed.add(o);
          } else {
            assigned.add(o);
          }
        }
        setState(() {
          _assignedOrders = assigned;
          _completedOrders = completed;
          _isLoading = false;
          _error = null;
        });
      } else {
        setState(() {
          _isLoading = false;
          _error = result['message']?.toString() ?? 'Failed to load orders';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Failed to load orders: $e';
      });
    }
  }

  bool _isLocalOrder(Map<String, dynamic> order) {
    final type = (order['order_type'] ?? order['orderType'] ?? '')
        .toString()
        .toLowerCase();
    final grade = (order['grade'] ?? '').toString().toLowerCase();
    final kind = (order['type'] ?? '').toString().toLowerCase();
    return type.contains('local') ||
        grade.contains('local') ||
        kind.contains('local');
  }

  bool _isAirportOrder(Map<String, dynamic> order) {
    final type = (order['order_type'] ?? order['orderType'] ?? '')
        .toString()
        .toLowerCase();
    final grade = (order['grade'] ?? '').toString().toLowerCase();
    final kind = (order['type'] ?? '').toString().toLowerCase();
    return type.contains('airport') ||
        type.contains('line') ||
        type.contains('box') ||
        grade.contains('airport') ||
        kind.contains('airport') ||
        kind.contains('line') ||
        kind.contains('box') ||
        order['stage3_assignment'] != null ||
        order['stage3_summary_data'] != null;
  }

  Map<String, dynamic> _stageForOrder(
    Map<String, dynamic> order,
    bool isLocalPickup,
  ) {
    if (isLocalPickup) {
      return order['stage1_summary_data'] as Map<String, dynamic>? ??
          <String, dynamic>{};
    }
    return order['stage3_summary_data'] as Map<String, dynamic>? ??
        order['stage3_assignment'] as Map<String, dynamic>? ??
        order['stage1_summary_data'] as Map<String, dynamic>? ??
        <String, dynamic>{};
  }

  Widget _buildOrderCardFromOrder(
    BuildContext context, {
    required Map<String, dynamic> order,
    required bool isLocalPickup,
  }) {
    final stage = _stageForOrder(order, isLocalPickup);
    final statusRaw = (order['status'] ?? 'Assigned').toString();
    final status = statusRaw.replaceAll('_', ' ');
    final statusLower = statusRaw.toLowerCase();

    Color statusColor = const Color(0xFFFFB300);
    Color statusBgColor = const Color(0xFFFFF4E0);
    if (statusLower == 'completed' || statusLower == 'delivered') {
      statusColor = const Color(0xFF00A86B);
      statusBgColor = const Color(0xFFE0F7F0);
    } else if (statusLower == 'in_transit') {
      statusColor = const Color(0xFF4A90E2);
      statusBgColor = const Color(0xFFE3F2FD);
    }

    final orderId =
        order['order_code'] ?? order['order_id'] ?? order['id'] ?? 'N/A';
    final fromTitle =
        stage['pickup_location'] ?? stage['from_location'] ?? 'N/A';
    final fromLocation = stage['pickup_address'] ?? stage['from_address'] ?? '';
    final toTitle = stage['delivery_location'] ?? stage['to_location'] ?? 'N/A';
    final toLocation = stage['delivery_address'] ?? stage['to_address'] ?? '';
    final itemName = stage['item_name'] ?? 'Items';
    final weight = stage['weight'] ?? stage['quantity'] ?? 'N/A';

    return _buildOrderCard(
      context,
      orderId: orderId.toString(),
      orderType: isLocalPickup ? 'Local Pickup' : 'Line Airport',
      status: status,
      statusColor: statusColor,
      statusBgColor: statusBgColor,
      fromTitle: fromTitle.toString(),
      fromLocation: fromLocation.toString(),
      toTitle: toTitle.toString(),
      toLocation: toLocation.toString(),
      itemIcon: isLocalPickup ? '🥬' : '📦',
      itemName: itemName.toString(),
      itemWeight: '$weight kg',
      isLocalPickup: isLocalPickup,
    );
  }

  Widget _buildOrderCard(
    BuildContext context, {
    required String orderId,
    required String orderType,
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
    required bool isLocalPickup,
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
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Type Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Color(0xFF00A86B).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              orderType,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF00A86B),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Status Badge and Order ID Row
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
                  status,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
              Text(
                'Order $orderId',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF00A86B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // From/To Section with Vertical Timeline
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline Column
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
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
                    decoration: BoxDecoration(
                      color: Color(0xFF00A86B),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // From/To Text Column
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

              // View Button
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
                          builder: (context) => isLocalPickup
                              ? RouteInformationPage()
                              : AirportInformationPage(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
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

          // Item Info
          Row(
            children: [
              Text(itemIcon, style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                '$itemName - $itemWeight',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white70 : Colors.grey[700],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Custom painter for dotted line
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
