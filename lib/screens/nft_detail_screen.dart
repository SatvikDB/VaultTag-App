import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/auth_provider.dart';
import '../providers/nft_provider.dart';
import '../config/api_config.dart';
import 'scan_nfc_screen.dart';

class NFTDetailScreen extends StatefulWidget {
  final Map<String, dynamic> nft;
  const NFTDetailScreen({super.key, required this.nft});

  @override
  State<NFTDetailScreen> createState() => _NFTDetailScreenState();
}

class _NFTDetailScreenState extends State<NFTDetailScreen> {
  bool _isRedeeming = false;

  Future<void> _redeem() async {
    setState(() => _isRedeeming = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final result = await Provider.of<NFTProvider>(context, listen: false)
        .redeemNFT(widget.nft['tokenId'].toString(), auth.token!);
    
    if (mounted) {
      setState(() => _isRedeeming = false);
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully Redeemed!')),
        );
        Navigator.pop(context); // Go back and refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${result['message']}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final nft = widget.nft;
    final isRedeemed = nft['isRedeemed'] == true;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: CachedNetworkImage(
                imageUrl: ApiConfig.getImageUrl(nft['imageUrl']),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            nft['productName'] ?? nft['name'] ?? 'Unnamed Product',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          '#${nft['tokenId']}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF00C4A0)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isRedeemed ? Colors.red[50] : Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isRedeemed ? 'REDEEMED' : 'ACTIVE / UNUSED',
                        style: TextStyle(
                          color: isRedeemed ? Colors.red : Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Product Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Text(
                      nft['description'] ?? 'No description provided for this luxury item.',
                      style: const TextStyle(color: Colors.grey, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    _buildInfoRow('Category', nft['category'] ?? 'General'),
                    _buildInfoRow('Serial Number', nft['serialNumber'] ?? 'N/A'),
                    _buildInfoRow('NFC Tag UID', nft['nfcUid'] ?? 'Not Linked'),
                    const SizedBox(height: 32),
                    if (!isRedeemed) ...[
                      ElevatedButton(
                        onPressed: _isRedeeming ? null : _redeem,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                        ),
                        child: _isRedeeming 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('REDEEM PHYSICAL PRODUCT'),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ScanNFCScreen(expectedTokenId: nft['tokenId'].toString()),
                            ),
                          );
                        },
                        icon: const Icon(Icons.verified_user_rounded),
                        label: const Text('VERIFY PHYSICAL PRODUCT'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 56),
                          backgroundColor: const Color(0xFF00C4A0),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {
                        launchUrl(Uri.parse('https://amoy.polygonscan.com/address/0x5FbDB2315678afecb367f032d93F642f64180aa3'));
                      },
                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                      child: const Text('VIEW ON POLYGONSCAN'),
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
