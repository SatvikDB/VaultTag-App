import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/nft_provider.dart';

class VerifyResultScreen extends StatefulWidget {
  final String tokenId;
  const VerifyResultScreen({super.key, required this.tokenId});

  @override
  State<VerifyResultScreen> createState() => _VerifyResultScreenState();
}

class _VerifyResultScreenState extends State<VerifyResultScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _verify();
  }

  Future<void> _verify() async {
    final result = await Provider.of<NFTProvider>(context, listen: false)
        .verifyNFT(widget.tokenId);
    setState(() {
      _result = result;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verification')),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _buildResult(),
    );
  }

  Widget _buildResult() {
    if (_result == null || _result!['success'] == false) {
      return _buildStateView(
        icon: Icons.cancel,
        color: Colors.red,
        title: 'VERIFICATION FAILED',
        message: _result?['message'] ?? 'This product could not be found on the blockchain.',
      );
    }

    final data = _result!['data'];
    if (data == null) {
      return _buildStateView(
        icon: Icons.error_outline,
        color: Colors.red,
        title: 'DATA ERROR',
        message: 'The server returned an invalid response. Please try again.',
      );
    }

    final isRedeemed = data['status'] == 'already_redeemed';

    if (isRedeemed) {
      return _buildStateView(
        icon: Icons.warning_rounded,
        color: Colors.orange,
        title: 'ALREADY REDEEMED',
        message: 'This product was authentic but has already been redeemed.',
        nft: data,
      );
    }

    if (data['status'] == 'authentic') {
      return _buildStateView(
        icon: Icons.verified,
        color: const Color(0xFF00C4A0),
        title: 'AUTHENTIC PRODUCT',
        message: 'Verified on Polygon Blockchain via VaultTag Protocol.',
        nft: data,
      );
    }

    return _buildStateView(
      icon: Icons.cancel,
      color: Colors.red,
      title: 'NOT AUTHENTIC',
      message: 'This product could not be verified in our system.',
    );
  }

  Widget _buildStateView({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    Map<String, dynamic>? nft,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Icon(icon, size: 100, color: color),
          const SizedBox(height: 20),
          Text(title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          if (nft != null) ...[
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: nft['imageUrl'] ?? '',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nft['product'] ?? 'Unknown Product', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Serial: ${nft['serialNumber']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text('Token ID: #${widget.tokenId}', style: const TextStyle(color: Color(0xFF00C4A0), fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
            child: const Text('SCAN ANOTHER'),
          ),
        ],
      ),
    );
  }
}
