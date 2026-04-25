import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';
import 'package:ndef_record/ndef_record.dart';

import 'package:lottie/lottie.dart';
import 'verify_result_screen.dart';

class ScanNFCScreen extends StatefulWidget {
  final String? expectedTokenId;
  const ScanNFCScreen({super.key, this.expectedTokenId});

  @override
  State<ScanNFCScreen> createState() => _ScanNFCScreenState();
}

class _ScanNFCScreenState extends State<ScanNFCScreen> {
  bool _isScanning = false;
  String _statusMessage = 'Ready to Scan';

  @override
  void initState() {
    super.initState();
    _startNfcSession();
  }

  @override
  void dispose() {
    NfcManager.instance.stopSession();
    super.dispose();
  }

  void _startNfcSession() async {
    bool isAvailable = await NfcManager.instance.isAvailable();
    if (!isAvailable) {
      setState(() => _statusMessage = 'NFC is not available on this device');
      return;
    }

    setState(() {
      _isScanning = true;
      if (widget.expectedTokenId != null) {
        _statusMessage = 'Verify Product #${widget.expectedTokenId}';
      }
    });

    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443},
      onDiscovered: (NfcTag tag) async {
        try {
          final tagNdef = Ndef.from(tag);
          if (tagNdef == null) {
            setState(() => _statusMessage = 'Tag is not NDEF formatted');
            return;
          }

          final message = await tagNdef.read();
          if (message == null || message.records.isEmpty) {
            setState(() => _statusMessage = 'Tag is empty or invalid');
            return;
          }

          final record = message.records.first;
          String scannedId = '';
          
          try {
            if (record.typeNameFormat == TypeNameFormat.wellKnown) {
              final type = String.fromCharCodes(record.type);
              if (type == 'T') {
                // Text record: [status_byte][lang_code][text_payload]
                if (record.payload.isNotEmpty) {
                  final status = record.payload[0];
                  final langCodeLen = status & 0x3F;
                  if (record.payload.length > 1 + langCodeLen) {
                    scannedId = utf8.decode(record.payload.sublist(1 + langCodeLen));
                  }
                }
              } else if (type == 'U') {
                // URI record: [prefix_code][uri_payload]
                if (record.payload.length > 1) {
                  final fullUri = utf8.decode(record.payload.sublist(1));
                  if (fullUri.contains('tokenId=')) {
                    scannedId = fullUri.split('tokenId=').last;
                  } else if (fullUri.contains('/verify/')) {
                    scannedId = fullUri.split('/verify/').last;
                  } else {
                    scannedId = fullUri;
                  }
                }
              }
            }
          } catch (parseErr) {
            debugPrint('Record parsing error: $parseErr');
            // Continue with empty scannedId to trigger error message below
          }
          
          scannedId = scannedId.trim();
          if (scannedId.contains('vt_id:')) {
            scannedId = scannedId.split('vt_id:').last.trim();
          }

          // Always stop session before any navigation or state change that might pop the screen
          await NfcManager.instance.stopSession();

          if (widget.expectedTokenId != null) {
            if (scannedId == widget.expectedTokenId) {
              if (mounted) {
                setState(() => _statusMessage = '✅ MATCH: Authenticity Verified!');
                _showVerificationSuccess();
              }
            } else {
              if (mounted) {
                setState(() => _statusMessage = '❌ MISMATCH: Tag ID ($scannedId) differs');
              }
            }
          } else {
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VerifyResultScreen(tokenId: scannedId),
                ),
              ).then((_) {
                if (mounted) _startNfcSession();
              });
            }
          }
        } catch (e) {
          debugPrint('NFC Error: $e');
          if (mounted) {
             setState(() => _statusMessage = 'Error reading tag. Try again.');
          }
        }
      },
    );
  }

  void _showVerificationSuccess() {
    NfcManager.instance.stopSession();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Center(child: Text('Authentic Product')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_rounded, size: 80, color: Color(0xFF00C4A0)),
            const SizedBox(height: 20),
            Text('This physical product matches NFT #${widget.expectedTokenId} in your vault.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('DONE', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00C4A0))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Product')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'HOLD TAG NEAR PHONE',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.5),
            ),
            const SizedBox(height: 40),
            Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: const Color(0xFF00C4A0).withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(Icons.nfc, size: 100, color: const Color(0xFF00C4A0).withOpacity(0.5)),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              _statusMessage,
              style: const TextStyle(color: Colors.grey),
            ),
            if (_isScanning)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: CircularProgressIndicator(color: Color(0xFF00C4A0)),
              ),
          ],
        ),
      ),
    );
  }
}
