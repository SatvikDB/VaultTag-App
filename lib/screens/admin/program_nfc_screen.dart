import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';
import 'package:ndef_record/ndef_record.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/nft_provider.dart';

class ProgramNFCScreen extends StatefulWidget {
  const ProgramNFCScreen({super.key});

  @override
  State<ProgramNFCScreen> createState() => _ProgramNFCScreenState();
}

class _ProgramNFCScreenState extends State<ProgramNFCScreen> {
  List<dynamic> _nfts = [];
  bool _isLoading = false;
  Map<String, dynamic>? _selectedNft;
  String _statusMessage = 'Select an NFT to program';
  bool _isWriting = false;

  @override
  void initState() {
    super.initState();
    _fetchNFTs();
  }

  Future<void> _fetchNFTs() async {
    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final nftProvider = Provider.of<NFTProvider>(context, listen: false);
    
    await nftProvider.fetchAllNfts(auth.token!); 
    setState(() {
      _nfts = nftProvider.allNfts.where((n) => n['nfcUid'] == null).toList();
      _isLoading = false;
    });
  }

  void _startWriting() async {
    if (_selectedNft == null) return;

    setState(() {
      _isWriting = true;
      _statusMessage = 'TAP BLANK NFC TAG TO PROGRAM';
    });

    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443},
      onDiscovered: (NfcTag tag) async {
        try {
          final ndef = Ndef.from(tag);
          if (ndef == null || !ndef.isWritable) {
            setState(() => _statusMessage = 'Tag is not writable or not NDEF');
            await NfcManager.instance.stopSession();
            return;
          }

          // Create NDEF Text Record manually for "vt_id:TOKEN_ID"
          final text = 'vt_id:${_selectedNft!['tokenId']}';
          final textPayload = Uint8List.fromList([
            0x02, // Status byte: UTF-8 encoding + 2-byte language code length
            ...utf8.encode('en'),
            ...utf8.encode(text),
          ]);
          final textRecord = NdefRecord(
            typeNameFormat: TypeNameFormat.wellKnown,
            type: Uint8List.fromList([0x54]), // 'T'
            identifier: Uint8List.fromList([]),
            payload: textPayload,
          );

          // Create NDEF URI Record manually
          final uri = 'https://vaulttag.com/verify/${_selectedNft!['tokenId']}';
          final uriPayload = Uint8List.fromList([
            0x00, // Prefix: None (raw)
            ...utf8.encode(uri),
          ]);
          final uriRecord = NdefRecord(
            typeNameFormat: TypeNameFormat.wellKnown,
            type: Uint8List.fromList([0x55]), // 'U'
            identifier: Uint8List.fromList([]),
            payload: uriPayload,
          );

          final NdefMessage message = NdefMessage(records: [textRecord, uriRecord]);

          await ndef.write(message: message);
          
          final String nfcUid = (tag.data as dynamic)['nfca']?['identifier']
              ?.map((e) => e.toRadixString(16).padLeft(2, '0'))
              .join(':').toUpperCase() ?? 'UNKNOWN';

          final auth = Provider.of<AuthProvider>(context, listen: false);
          final result = await Provider.of<NFTProvider>(context, listen: false)
              .linkTag(_selectedNft!['tokenId'].toString(), nfcUid, auth.token!);

          if (result['success']) {
            setState(() {
              _statusMessage = '✅ SUCCESS: Tag programmed and linked!';
              _selectedNft = null;
              _isWriting = false;
            });
            _fetchNFTs(); 
          } else {
            setState(() => _statusMessage = '❌ Linked failed: ${result['message']}');
          }

          await NfcManager.instance.stopSession();
        } catch (e) {
          setState(() => _statusMessage = '❌ Error: $e');
          await NfcManager.instance.stopSession();
        } finally {
          if (mounted) setState(() => _isWriting = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Program NFC Tags'),
        actions: [
          IconButton(onPressed: _fetchNFTs, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF00C4A0).withOpacity(0.1),
            child: Column(
              children: [
                Icon(
                  _isWriting ? Icons.nfc : Icons.settings_input_antenna,
                  size: 48,
                  color: const Color(0xFF00C4A0),
                ),
                const SizedBox(height: 12),
                Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _nfts.isEmpty
                    ? const Center(child: Text('No unlinked NFTs found'))
                    : ListView.builder(
                        itemCount: _nfts.length,
                        itemBuilder: (context, index) {
                          final nft = _nfts[index];
                          final isSelected = _selectedNft == nft;
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundImage: NetworkImage(nft['imageUrl'] ?? ''),
                            ),
                            title: Text(nft['productName'] ?? 'Unnamed Product'),
                            subtitle: Text('Token ID: #${nft['tokenId']}'),
                            trailing: isSelected 
                              ? const Icon(Icons.check_circle, color: Color(0xFF00C4A0))
                              : null,
                            onTap: () {
                              setState(() {
                                _selectedNft = nft;
                                _statusMessage = 'Ready to program #${nft['tokenId']}';
                              });
                            },
                          );
                        },
                      ),
          ),
          if (_selectedNft != null && !_isWriting)
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: _startWriting,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 60),
                  backgroundColor: const Color(0xFF00C4A0),
                ),
                child: const Text('PROGRAM TAG', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
        ],
      ),
    );
  }
}
