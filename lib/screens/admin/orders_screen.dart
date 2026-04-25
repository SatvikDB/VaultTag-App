import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import 'package:intl/intl.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  @override
  void initState() {
    super.initState();
    _refreshOrders();
  }

  Future<void> _refreshOrders() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await Provider.of<OrderProvider>(context, listen: false).fetchAllOrders(auth.token!);
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Manage Orders', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(onPressed: _refreshOrders, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: orderProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00D4AA)))
          : orderProvider.allOrders.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _refreshOrders,
                  color: const Color(0xFF00D4AA),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    itemCount: orderProvider.allOrders.length,
                    itemBuilder: (context, index) {
                      final order = orderProvider.allOrders[index];
                      return _buildOrderCard(order);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[200]),
          const SizedBox(height: 16),
          const Text('No orders to process', style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildOrderCard(dynamic order) {
    final status = order['status'] ?? 'pending';
    final paymentRef = order['paymentRef'] ?? 'No Reference';
    final buyer = order['buyer'] ?? 'Unknown Buyer';
    final String dateStr = order['createdAt'] != null 
        ? DateFormat('dd MMM, HH:mm').format(DateTime.parse(order['createdAt']))
        : 'N/A';

    Color statusColor;
    switch (status) {
      case 'accepted': statusColor = const Color(0xFF00D4AA); break;
      case 'rejected': statusColor = Colors.redAccent; break;
      case 'completed': statusColor = Colors.blue; break;
      default: statusColor = Colors.orange;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey[100]!),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order['orderId'] ?? order['_id'].toString().substring(0, 8).toUpperCase()}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  status.toUpperCase(),
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('BUYER', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                        Text(buyer, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    Text(dateStr, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('ITEMS', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                ... (order['items'] as List).map((item) => Text(
                  '• ${item['productName']} (ID: ${item['tokenId']})',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                )),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.payment_rounded, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      const Text('REF:', style: TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          paymentRef,
                          style: const TextStyle(fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${order['total']}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    _buildActionButtons(order, status),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(dynamic order, String status) {
    if (status == 'pending') {
      return Row(
        children: [
          ElevatedButton(
            onPressed: () => _handleStatus(order['orderId'] ?? order['_id'], 'accepted'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00D4AA),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text('ACCEPT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => _handleStatus(order['orderId'] ?? order['_id'], 'rejected'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: const BorderSide(color: Colors.redAccent),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('REJECT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      );
    } else if (status == 'accepted') {
      return ElevatedButton.icon(
        onPressed: () => _showTransferConfirm(order),
        icon: const Icon(Icons.send_rounded, size: 16),
        label: const Text('TRANSFER NFT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          elevation: 0,
        ),
      );
    } else if (status == 'completed') {
      return const Row(
        children: [
          Icon(Icons.check_circle, color: Colors.blue, size: 16),
          SizedBox(width: 4),
          Text('COMPLETED', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      );
    }
    return const SizedBox();
  }

  void _handleStatus(String orderId, String status) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final result = await Provider.of<OrderProvider>(context, listen: false)
        .updateOrderStatus(orderId, status, auth.token!);
    
    if (mounted) {
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order ${status.toUpperCase()} Successfully')),
        );
        _refreshOrders();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${result['message']}')),
        );
      }
    }
  }

  void _showTransferConfirm(dynamic order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Transfer'),
        content: Text('Are you sure you want to transfer the NFT(s) to ${order['buyer']}? This action is irreversible on the blockchain.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _performTransfer(order['orderId'] ?? order['_id']);
            },
            child: const Text('CONFIRM TRANSFER', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _performTransfer(String orderId) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    // Show loading
    showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.blue)));

    final result = await Provider.of<OrderProvider>(context, listen: false).transferOrder(orderId, auth.token!);
    
    if (mounted) {
      Navigator.pop(context); // Remove loading
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('NFTs Transferred Successfully!'), backgroundColor: Colors.blue),
        );
        _refreshOrders();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Transfer Failed: ${result['message']}')),
        );
      }
    }
  }
}
