import 'package:flutter/material.dart';
import '../../core/services/link_scanner_service.dart';

class LinkScannerTestScreen extends StatefulWidget {
  const LinkScannerTestScreen({super.key});

  @override
  State<LinkScannerTestScreen> createState() => _LinkScannerTestScreenState();
}

class _LinkScannerTestScreenState extends State<LinkScannerTestScreen> {
  String _status = 'Checking...';
  String _scanResult = '';

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    try {
      final hasPermission = await LinkScannerService.hasAccessibilityPermission();
      final isActive = await LinkScannerService.isLinkScanningActive();
      
      setState(() {
        _status = 'Permission: $hasPermission\nActive: $isActive';
      });
    } catch (e) {
      setState(() {
        _status = 'Error: $e';
      });
    }
  }

  Future<void> _testScan() async {
    try {
      final result = await LinkScannerService.scanUrl('https://clubvegaming.com');
      setState(() {
        _scanResult = 'URL: ${result.url}\nStatus: ${result.status.name}\nThreats: ${result.threats.join(', ')}';
      });
    } catch (e) {
      setState(() {
        _scanResult = 'Scan Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Link Scanner Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Status:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_status),
            const SizedBox(height: 20),
            
            ElevatedButton(
              onPressed: _checkStatus,
              child: const Text('Refresh Status'),
            ),
            const SizedBox(height: 10),
            
            ElevatedButton(
              onPressed: () async {
                await LinkScannerService.requestAccessibilityPermission();
              },
              child: const Text('Request Permission'),
            ),
            const SizedBox(height: 10),
            
            ElevatedButton(
              onPressed: _testScan,
              child: const Text('Test Scan URL'),
            ),
            const SizedBox(height: 20),
            
            const Text('Scan Result:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_scanResult),
          ],
        ),
      ),
    );
  }
}