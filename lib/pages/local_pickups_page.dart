import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LocalPickupsPage extends StatefulWidget {
  const LocalPickupsPage({super.key});

  @override
  State<LocalPickupsPage> createState() => _LocalPickupsPageState();
}

class _LocalPickupsPageState extends State<LocalPickupsPage> {
  List<Map<String, dynamic>> assignedOrders = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAssignedOrders();
  }

  /// Load only Local Grade orders assigned to this driver.
  /// Uses local-order API first; falls back to assigned orders filtered by type.
  Future<void> _loadAssignedOrders() async {
    try {
      setState(() => isLoading = true);
      final info = await AuthService().getDriverInfo();
      final driverId = info['did'] ?? info['id'] ?? '';

      // Prefer dedicated local-order API (returns only this driver's local orders).
      var result = await AuthService().getLocalOrders();

      // Fallback: use assigned orders and filter to Local Grade / Local Pickup only.
      if (!(result['success'] == true &&
          (result['data'] as List?)?.isNotEmpty == true)) {
        final assigned = await AuthService().getAssignedOrders(driverId);
        if (assigned['success'] == true && assigned['data'] != null) {
          final list = List<Map<String, dynamic>>.from(
            assigned['data'] as List,
          );
          result = {
            'success': true,
            'data': list.where(_isLocalGradeOrder).toList(),
          };
        }
      }

      if (!mounted) return;
      setState(() {
        assignedOrders = result['data'] is List
            ? List<Map<String, dynamic>>.from(result['data'] as List)
            : [];
        isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  bool _isLocalGradeOrder(Map<String, dynamic> order) {
    final type = (order['order_type'] ?? order['orderType'] ?? '')
        .toString()
        .toLowerCase();
    final grade = (order['grade'] ?? '').toString().toLowerCase();
    return type.contains('local') ||
        grade.contains('local') ||
        (order['type'] ?? '').toString().toLowerCase().contains('local');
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
          'Local Pickups',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF00A86B)),
            )
          : assignedOrders.isEmpty
          ? _buildEmptyState(isDarkMode)
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: assignedOrders.length,
              itemBuilder: (context, index) {
                final order = assignedOrders[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildOrderCard(context, order),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_shipping, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No Orders Assigned',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You have no local pickup orders assigned at the moment.',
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

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final stage1Data = order['stage1_summary_data'] ?? {};

    final status = order['status'] ?? 'Pending';
    final orderId = order['order_id'] ?? 'N/A';

    Color statusColor = const Color(0xFFFFB300);
    Color statusBgColor = const Color(0xFFFFF4E0);

    switch (status.toLowerCase()) {
      case 'in_transit':
        statusColor = const Color(0xFF4A90E2);
        statusBgColor = const Color(0xFFE3F2FD);
        break;
      case 'completed':
        statusColor = const Color(0xFF00A86B);
        statusBgColor = const Color(0xFFE0F7F0);
        break;
    }

    return GestureDetector(
      onTap: () {
        // Simple navigation without parameters for now
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order #$orderId selected'),
            backgroundColor: const Color(0xFF00A86B),
          ),
        );
      },
      child: Container(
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
                    status.replaceAll('_', ' ').toUpperCase(),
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
                      color: const Color(0xFF00A86B),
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
                        'From: ${stage1Data['pickup_location'] ?? 'N/A'}',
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
                        stage1Data['pickup_address'] ?? 'Address not available',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'To: ${stage1Data['delivery_location'] ?? 'N/A'}',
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
                        stage1Data['delivery_address'] ??
                            'Address not available',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF00A86B).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Text('📦', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stage1Data['item_name'] ?? 'Items',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDarkMode
                                ? Colors.white
                                : const Color(0xFF1A1A1A),
                          ),
                        ),
                        Text(
                          '${stage1Data['quantity'] ?? 'N/A'} ${stage1Data['unit'] ?? ''}',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDarkMode
                                ? Colors.white70
                                : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${stage1Data['weight'] ?? 'N/A'} kg',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF00A86B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
