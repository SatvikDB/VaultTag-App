import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/nft_provider.dart';
import 'link_nfc_screen.dart';

class MintNFTScreen extends StatefulWidget {
  const MintNFTScreen({super.key});

  @override
  State<MintNFTScreen> createState() => _MintNFTScreenState();
}

class _MintNFTScreenState extends State<MintNFTScreen> {
  final _nameController = TextEditingController();
  final _serialController = TextEditingController();
  final _imageController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedCategory = 'Shoes';
  bool _isLoading = false;

  Future<void> _mint() async {
    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    final nftData = {
      'name': _nameController.text,
      'serialNumber': _serialController.text,
      'category': _selectedCategory,
      'description': _descController.text,
      'imageUrl': _imageController.text,
      'price': 0, // Admin minting for stock
    };

    final result = await Provider.of<NFTProvider>(context, listen: false)
        .mintNFT(nftData, auth.token!);

    if (mounted) {
      setState(() => _isLoading = false);
      if (result['success']) {
        final tokenId = result['nft']['tokenId'];
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => LinkNFCScreen(tokenId: tokenId.toString()),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Minting failed: ${result['message']}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mint New NFT')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Product Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _serialController,
              decoration: const InputDecoration(labelText: 'Serial Number', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
              items: ['Shoes', 'Watches', 'Bags', 'Apparel']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedCategory = v!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _imageController,
              decoration: const InputDecoration(labelText: 'Image URL', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _mint,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 56)),
              child: _isLoading ? const CircularProgressIndicator() : const Text('MINT ON BLOCKCHAIN'),
            ),
          ],
        ),
      ),
    );
  }
}
