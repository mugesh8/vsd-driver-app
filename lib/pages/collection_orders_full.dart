import 'package:flutter/material.dart';
import 'collection_information_page.dart';

class CollectionOrdersFullPage extends StatelessWidget {
  const CollectionOrdersFullPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;

        return Scaffold(
          backgroundColor: isDarkMode
              ? const Color(0xFF121212)
              : const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: isDarkMode
                ? const Color(0xFF1E1E1E)
                : Colors.white,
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
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildOrderCard(
                context,
                orderId: '#VEG-157',
                status: 'Pending',
                statusColor: Color(0xFFFFB300),
                statusBgColor: Color(0xFFFFF4E0),
                fromTitle: 'Farmer Murthy',
                fromLocation: 'Hebbal Village, Bangalore',
                toTitle: 'Packing Unit A',
                toLocation: 'Whitefield Industrial Area',
                itemIcon: '🥬',
                itemName: 'Cabbage',
                itemWeight: '50kg',
              ),
              const SizedBox(height: 16),
              _buildOrderCard(
                context,
                orderId: '#VEG-158',
                status: 'In Transit',
                statusColor: Color(0xFF4A90E2),
                statusBgColor: Color(0xFFE3F2FD),
                fromTitle: 'Supplier Krishna',
                fromLocation: 'Doddaballapur Market',
                toTitle: 'Packing Unit B',
                toLocation: 'Electronics City Phase 1',
                itemIcon: '🥕',
                itemName: 'Carrot',
                itemWeight: '75kg',
              ),
              const SizedBox(height: 16),
              _buildOrderCard(
                context,
                orderId: '#VEG-159',
                status: 'Completed',
                statusColor: Color(0xFF00A86B),
                statusBgColor: Color(0xFFE0F7F0),
                fromTitle: 'Farmer Ravi',
                fromLocation: 'Anekal Village',
                toTitle: 'Packing Unit A',
                toLocation: 'Delivered at 2:30 PM',
                itemIcon: '🥔',
                itemName: 'Potato',
                itemWeight: '100kg',
                isCompleted: true,
              ),
              const SizedBox(height: 16),
              _buildOrderCard(
                context,
                orderId: '#VEG-156',
                status: 'Completed',
                statusColor: Color(0xFF00A86B),
                statusBgColor: Color(0xFFE0F7F0),
                fromTitle: 'Farmer Kumar',
                fromLocation: 'Kolar District',
                toTitle: 'Packing Unit C',
                toLocation: 'Delivered at 1:45 PM',
                itemIcon: '🍅',
                itemName: 'Tomato',
                itemWeight: '80kg',
                isCompleted: true,
              ),
              const SizedBox(height: 16),
              _buildOrderCard(
                context,
                orderId: '#VEG-155',
                status: 'Completed',
                statusColor: Color(0xFF00A86B),
                statusBgColor: Color(0xFFE0F7F0),
                fromTitle: 'Supplier Rajesh',
                fromLocation: 'Mandya Market',
                toTitle: 'Packing Unit A',
                toLocation: 'Delivered at 11:20 AM',
                itemIcon: '🥒',
                itemName: 'Cucumber',
                itemWeight: '60kg',
                isCompleted: true,
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                          builder: (context) => RouteInformationPage(),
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
