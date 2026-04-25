import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'UPI';
  bool _isProcessing = false;
  bool _showIdPrompt = false;
  final TextEditingController _idController = TextEditingController();

  Future<void> _startPaymentFlow() async {
    setState(() => _isProcessing = true);
    
    // Step 1: Simulate Payment Animation
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      setState(() {
        _isProcessing = false;
        _showIdPrompt = true;
      });
    }
  }

  Future<void> _submitTransactionId() async {
    if (_idController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid Transaction ID')),
      );
      return;
    }

    final cart = Provider.of<CartProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    setState(() => _isProcessing = true);

    final orderData = {
      'items': cart.items.map((i) => {
        'tokenId': i['tokenId'],
        'productName': i['productName'] ?? i['name'],
        'price': i['price'],
        'imageUrl': i['imageUrl'],
        'category': i['category'],
      }).toList(),
      'subtotal': cart.total,
      'fee': 0,
      'total': cart.total,
      'paymentMethod': _selectedMethod.toLowerCase(),
      'paymentRef': _idController.text.trim(),
    };

    print('Submitting Order: $orderData'); // Debug log

    final result = await orderProvider.createOrder(orderData, auth.token!);
    print('Order Result: $result'); // Debug log

    if (mounted) {
      setState(() => _isProcessing = false);
      if (result['success']) {
        cart.clearCart();
        _showSuccessDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment Failed: ${result['message']}')),
        );
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Center(child: Text('TRANSACTION COMPLETE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: const Color(0xFF00D4AA).withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.check_circle_rounded, size: 80, color: Color(0xFF00D4AA)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Your order has been placed successfully!',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              'Payment Reference: ${_idController.text}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            const Text(
              'The seller will verify your payment and transfer the NFT to your vault shortly.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Back to Cart
                Navigator.pop(context); // Back to Home
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00D4AA),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('GO TO MY ORDERS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Secure Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_showIdPrompt) ...[
                  const Text('Payment Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Items Total'),
                            Text('₹${cart.total}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total to Pay', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('₹${cart.total}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF00D4AA))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text('Select Payment Method', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildMethodCard('UPI', 'Pay with Google Pay, PhonePe, etc.', Icons.account_balance_wallet, const Color(0xFF00D4AA)),
                  const SizedBox(height: 12),
                  _buildMethodCard('METAMASK', 'Connect your Web3 wallet', Icons.security, const Color(0xFFE2761B)),
                  const SizedBox(height: 12),
                  _buildMethodCard('CARD', 'Credit or Debit Card', Icons.credit_card, Colors.blue),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: _isProcessing ? null : _startPaymentFlow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00D4AA),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 64),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 0,
                    ),
                    child: const Text('PROCEED TO PAY', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ] else ...[
                  // Transaction ID Prompt UI
                  const Center(
                    child: Icon(Icons.payment_rounded, size: 60, color: Color(0xFF00D4AA)),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Almost Done!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please complete the payment in your selected app and enter the Transaction ID below.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _idController,
                    decoration: InputDecoration(
                      labelText: 'Transaction ID / Reference Number',
                      hintText: 'e.g. 1234567890',
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.tag),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _isProcessing ? null : _submitTransactionId,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00D4AA),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: _isProcessing 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('SUBMIT & VERIFY', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => setState(() => _showIdPrompt = false),
                    child: const Center(child: Text('Change Payment Method', style: TextStyle(color: Colors.grey))),
                  ),
                ],
              ],
            ),
          ),
          
          // Full screen processing overlay
          if (_isProcessing && !_showIdPrompt)
            Container(
              color: Colors.white.withOpacity(0.9),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFF00D4AA), strokeWidth: 5),
                    const SizedBox(height: 24),
                    const Text(
                      'Contacting Gateway...',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                    ),
                    Text(
                      'Please do not close the app',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMethodCard(String method, String subtitle, IconData icon, Color color) {
    bool isSelected = _selectedMethod == method;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = method),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : Colors.grey[200]!,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: isSelected ? Colors.white : Colors.grey),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(method, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
            ),
            Radio(
              value: method,
              groupValue: _selectedMethod,
              activeColor: color,
              onChanged: (val) => setState(() => _selectedMethod = val as String),
            ),
          ],
        ),
      ),
    );
  }
}
