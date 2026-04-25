import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';

class NFCInspectorScreen extends StatefulWidget {
  const NFCInspectorScreen({super.key});

  @override
  State<NFCInspectorScreen> createState() => _NFCInspectorScreenState();
}

class _NFCInspectorScreenState extends State<NFCInspectorScreen> {
  bool _isScanning = false;
  Map<String, dynamic>? _tagData;
  List<String> _ndefRecords = [];
  String? _error;

  void _startScan() async {
    setState(() {
      _isScanning = true;
      _tagData = null;
      _ndefRecords = [];
      _error = null;
    });

    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443},
      onDiscovered: (NfcTag tag) async {
        try {
          setState(() {
            _tagData = Map<String, dynamic>.from(tag.data as Map);
          });

          final ndef = Ndef.from(tag);
          if (ndef != null) {
            final message = await ndef.read();
            if (message != null) {
              setState(() {
                _ndefRecords = message.records.map((record) {
                  return String.fromCharCodes(record.payload);
                }).toList();
              });
            }
          }
          await NfcManager.instance.stopSession();
        } catch (e) {
          setState(() => _error = e.toString());
          await NfcManager.instance.stopSession();
        } finally {
          if (mounted) setState(() => _isScanning = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NFC Inspector')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Icon(
                    _isScanning ? Icons.radar : Icons.nfc_rounded,
                    size: 80,
                    color: _isScanning ? const Color(0xFF00C4A0) : Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isScanning ? null : _startScan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00C4A0),
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    ),
                    child: Text(_isScanning ? 'SCANNING...' : 'START INSPECTOR'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            if (_error != null)
              Text('Error: $_error', style: const TextStyle(color: Colors.red)),
            if (_tagData != null) ...[
              const Text('RAW DATA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const Divider(),
              Text(_tagData.toString()),
              const SizedBox(height: 24),
              const Text('NDEF RECORDS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const Divider(),
              if (_ndefRecords.isEmpty)
                const Text('No NDEF records found', style: TextStyle(color: Colors.grey))
              else
                ..._ndefRecords.map((record) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(record),
                  ),
                )),
            ],
          ],
        ),
      ),
    );
  }
}
