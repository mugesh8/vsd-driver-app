import 'package:flutter/material.dart';

class RouteInformationPage extends StatefulWidget {
  const RouteInformationPage({super.key});

  @override
  State<RouteInformationPage> createState() => _RouteInformationPageState();
}

class _RouteInformationPageState extends State<RouteInformationPage> {
  String currentStatus = 'Assigned';

  void _handleActionButton() {
    if (currentStatus == 'Assigned') {
      setState(() {
        currentStatus = 'In Transit';
      });
    } else if (currentStatus == 'In Transit') {
      setState(() {
        currentStatus = 'Collected';
      });
    } else if (currentStatus == 'Collected') {
      setState(() {
        currentStatus = 'Delivered';
      });
    } else if (currentStatus == 'Delivered') {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order completed successfully!'),
          backgroundColor: Color(0xFF00A86B),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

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
              'Route Information',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
              ),
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Route Information Section
                Container(
                  margin: const EdgeInsets.all(16),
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
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timeline Column
                      Column(
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Color(0xFF00A86B),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 2,
                            height: 160,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: CustomPaint(
                              painter: DottedLinePainter(
                                color: Color(0xFF00A86B),
                              ),
                            ),
                          ),
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Color(0xFF00A86B),
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),

                      // Route Details Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // PICKUP FROM
                            Text(
                              'PICKUP FROM',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF00A86B),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Farmer Murthy',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: isDarkMode
                                    ? Colors.white
                                    : const Color(0xFF1A1A1A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Hebbal Village, Bangalore North',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.phone,
                                  size: 16,
                                  color: isDarkMode
                                      ? Colors.white70
                                      : Colors.grey[600],
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '+91 98765 12345',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDarkMode
                                        ? Colors.white70
                                        : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '12.5 km • 25 mins',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF00A86B),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // DELIVER
                            Text(
                              'DELIVER',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF00A86B),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Packing Unit A',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: isDarkMode
                                    ? Colors.white
                                    : const Color(0xFF1A1A1A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Whitefield Industrial Area',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Gate 3, Bay 5',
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
                    ],
                  ),
                ),

                // Items to Collect Section
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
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
                        'Items to Collect',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: isDarkMode
                              ? Colors.white
                              : const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text('🥬', style: TextStyle(fontSize: 24)),
                              const SizedBox(width: 10),
                              Text(
                                'Cabbage',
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
                          Text(
                            '50 kg',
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
                ),
                const SizedBox(height: 16),

                // Collection Status Section
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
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
                        'Collection Status',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: isDarkMode
                              ? Colors.white
                              : const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Status Timeline
                      _buildStatusItem(
                        context,
                        icon: Icons.check,
                        iconColor: Colors.white,
                        iconBgColor: Color(0xFF00A86B),
                        title: 'Assigned',
                        subtitle: '9:00 AM',
                        subtitleColor: isDarkMode ? Colors.white70 : Colors.grey[600]!,
                        isLast: false,
                      ),
                      _buildStatusItem(
                        context,
                        icon: currentStatus == 'In Transit' || currentStatus == 'Collected' || currentStatus == 'Delivered' ? Icons.check : (currentStatus == 'Assigned' ? null : Icons.arrow_forward),
                        iconColor: Colors.white,
                        iconBgColor: currentStatus == 'In Transit' ? Color(0xFF2196F3) : (currentStatus == 'Collected' || currentStatus == 'Delivered' ? Color(0xFF00A86B) : Colors.transparent),
                        borderColor: currentStatus == 'Assigned' ? Colors.grey[300]! : null,
                        title: 'In Transit',
                        subtitle: currentStatus == 'In Transit' ? 'Current Status' : (currentStatus == 'Assigned' ? 'Pending' : '10:00 AM'),
                        subtitleColor: currentStatus == 'In Transit' ? Color(0xFF2196F3) : (currentStatus == 'Assigned' ? Colors.grey[400]! : (isDarkMode ? Colors.white70 : Colors.grey[600]!)),
                        isLast: false,
                      ),
                      _buildStatusItem(
                        context,
                        icon: currentStatus == 'Collected' ? Icons.arrow_forward : (currentStatus == 'Delivered' ? Icons.check : null),
                        iconColor: Colors.white,
                        iconBgColor: currentStatus == 'Collected' ? Color(0xFF2196F3) : (currentStatus == 'Delivered' ? Color(0xFF00A86B) : Colors.transparent),
                        borderColor: currentStatus == 'Assigned' || currentStatus == 'In Transit' ? Colors.grey[300]! : null,
                        title: 'Collected',
                        subtitle: currentStatus == 'Collected' ? 'Current Status' : (currentStatus == 'Delivered' ? '10:30 AM' : 'Pending'),
                        subtitleColor: currentStatus == 'Collected' ? Color(0xFF2196F3) : (currentStatus == 'Delivered' ? (isDarkMode ? Colors.white70 : Colors.grey[600]!) : Colors.grey[400]!),
                        isLast: false,
                      ),
                      _buildStatusItem(
                        context,
                        icon: currentStatus == 'Delivered' ? Icons.check : null,
                        iconColor: Colors.white,
                        iconBgColor: currentStatus == 'Delivered' ? Color(0xFF00A86B) : Colors.transparent,
                        borderColor: currentStatus != 'Delivered' ? Colors.grey[300]! : null,
                        title: 'Delivered to Packing',
                        subtitle: currentStatus == 'Delivered' ? '11:00 AM' : 'Pending',
                        subtitleColor: currentStatus == 'Delivered' ? (isDarkMode ? Colors.white70 : Colors.grey[600]!) : Colors.grey[400]!,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Bottom Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _handleActionButton,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF00A86B),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        currentStatus == 'Assigned'
                            ? 'Start'
                            : currentStatus == 'In Transit'
                                ? 'Mark Collected'
                                : currentStatus == 'Collected'
                                    ? 'Mark Delivered'
                                    : 'Complete',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusItem(
    BuildContext context, {
    IconData? icon,
    required Color iconColor,
    required Color iconBgColor,
    Color? borderColor,
    required String title,
    required String subtitle,
    required Color subtitleColor,
    required bool isLast,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
                border: borderColor != null
                    ? Border.all(color: borderColor, width: 2)
                    : null,
              ),
              child: icon != null
                  ? Icon(icon, color: iconColor, size: 20)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 50,
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: CustomPaint(
                  painter: DottedLinePainter(color: Colors.grey[300]!),
                ),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 14, color: subtitleColor),
                ),
              ],
            ),
          ),
        ),
      ],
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
