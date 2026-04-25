import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/nft_provider.dart';

class LinkNFCScreen extends StatefulWidget {
  final String tokenId;
  const LinkNFCScreen({super.key, required this.tokenId});

  @override
  State<LinkNFCScreen> createState() => _LinkNFCScreenState();
}

class _LinkNFCScreenState extends State<LinkNFCScreen> {
  String? _scannedUid;
  bool _isLinking = false;

  @override
  void initState() {
    super.initState();
    _startNfcSession();
  }

  void _startNfcSession() {
    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443},
      onDiscovered: (NfcTag tag) async {
        // Get the Hardware UID from the tag data
        final Map<String, dynamic> tagData = (tag as dynamic).data;
        final nfca = tagData['nfca'] as Map<String, dynamic>?;
        final List<int>? identifier = nfca != null ? List<int>.from(nfca['identifier']) : null;
        
        if (identifier != null) {
          final String uid = identifier.map((e) => e.toRadixString(16).padLeft(2, '0')).join(':').toUpperCase();
          setState(() => _scannedUid = uid);
          NfcManager.instance.stopSession();
        }
      },
    );
  }

  Future<void> _linkTag() async {
    if (_scannedUid == null) return;
    
    setState(() => _isLinking = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final result = await Provider.of<NFTProvider>(context, listen: false)
        .linkTag(widget.tokenId, _scannedUid!, auth.token!);
    
    if (mounted) {
      setState(() => _isLinking = false);
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('NFC Tag Linked Successfully!')));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Linking failed: ${result['message']}')));
        _startNfcSession(); // Retry
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Link NFC Tag')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('MINTED TOKEN ID: #${widget.tokenId}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            if (_scannedUid == null) ...[
              const Icon(Icons.nfc, size: 100, color: Colors.grey),
              const SizedBox(height: 20),
              const Text('TAP BLANK NFC TAG TO PHONE', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Colors.grey)),
            ] else ...[
              const Icon(Icons.check_circle, size: 100, color: Color(0xFF00C4A0)),
              const SizedBox(height: 20),
              Text('TAG DETECTED: $_scannedUid', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _isLinking ? null : _linkTag,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 56)),
                child: _isLinking ? const CircularProgressIndicator() : const Text('BIND TAG TO BLOCKCHAIN'),
              ),
              TextButton(onPressed: () => setState(() => _scannedUid = null), child: const Text('SCAN ANOTHER TAG')),
            ],
          ],
        ),
      ),
    );
  }
}
