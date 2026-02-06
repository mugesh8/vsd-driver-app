import 'package:flutter/material.dart';

class AllTransactionsPage extends StatelessWidget {
  const AllTransactionsPage({super.key});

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
              'All Transactions',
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
              _buildTransactionCard(
                context,
                amount: '₹2,450',
                date: 'Jan 15, 2024',
                time: '2:30 PM',
                orderId: '#VEG-157',
                status: 'Paid',
                statusColor: Color(0xFF00A86B),
                statusBgColor: Color(0xFFE0F7F0),
                description: 'Collection from Farmer Murthy',
              ),
              const SizedBox(height: 12),
              _buildTransactionCard(
                context,
                amount: '₹1,850',
                date: 'Jan 16, 2024',
                time: '11:45 AM',
                orderId: '#VEG-158',
                status: 'Pending',
                statusColor: Color(0xFFFFB300),
                statusBgColor: Color(0xFFFFF4E0),
                description: 'Collection from Supplier Krishna',
              ),
              const SizedBox(height: 12),
              _buildTransactionCard(
                context,
                amount: '₹2,100',
                date: 'Jan 16, 2024',
                time: '9:15 AM',
                orderId: '#AIR-201',
                status: 'Pending',
                statusColor: Color(0xFFFFB300),
                statusBgColor: Color(0xFFFFF4E0),
                description: 'Airport Delivery to Terminal 1',
              ),
              const SizedBox(height: 12),
              _buildTransactionCard(
                context,
                amount: '₹3,200',
                date: 'Jan 14, 2024',
                time: '4:20 PM',
                orderId: '#VEG-156',
                status: 'Paid',
                statusColor: Color(0xFF00A86B),
                statusBgColor: Color(0xFFE0F7F0),
                description: 'Collection from Farmer Kumar',
              ),
              const SizedBox(height: 12),
              _buildTransactionCard(
                context,
                amount: '₹2,800',
                date: 'Jan 13, 2024',
                time: '1:10 PM',
                orderId: '#VEG-155',
                status: 'Paid',
                statusColor: Color(0xFF00A86B),
                statusBgColor: Color(0xFFE0F7F0),
                description: 'Collection from Supplier Rajesh',
              ),
              const SizedBox(height: 12),
              _buildTransactionCard(
                context,
                amount: '₹3,500',
                date: 'Jan 12, 2024',
                time: '3:45 PM',
                orderId: '#AIR-199',
                status: 'Paid',
                statusColor: Color(0xFF00A86B),
                statusBgColor: Color(0xFFE0F7F0),
                description: 'Airport Delivery to Terminal 2',
              ),
              const SizedBox(height: 12),
              _buildTransactionCard(
                context,
                amount: '₹2,650',
                date: 'Jan 11, 2024',
                time: '12:30 PM',
                orderId: '#VEG-154',
                status: 'Paid',
                statusColor: Color(0xFF00A86B),
                statusBgColor: Color(0xFFE0F7F0),
                description: 'Collection from Farmer Ravi',
              ),
              const SizedBox(height: 12),
              _buildTransactionCard(
                context,
                amount: '₹1,950',
                date: 'Jan 10, 2024',
                time: '10:15 AM',
                orderId: '#VEG-153',
                status: 'Paid',
                statusColor: Color(0xFF00A86B),
                statusBgColor: Color(0xFFE0F7F0),
                description: 'Collection from Supplier Mohan',
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTransactionCard(
    BuildContext context, {
    required String amount,
    required String date,
    required String time,
    required String orderId,
    required String status,
    required Color statusColor,
    required Color statusBgColor,
    required String description,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                amount,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.receipt,
                size: 16,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
              const SizedBox(width: 6),
              Text(
                'Order $orderId',
                style: TextStyle(
                  fontSize: 13,
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.calendar_today,
                size: 16,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
              const SizedBox(width: 6),
              Text(
                '$date • $time',
                style: TextStyle(
                  fontSize: 13,
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
