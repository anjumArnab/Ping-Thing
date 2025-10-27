import 'package:flutter/material.dart';
import '../services/network_service.dart';

class PingThingHome extends StatefulWidget {
  const PingThingHome({super.key});

  @override
  State<PingThingHome> createState() => _PingThingHomeState();
}

class _PingThingHomeState extends State<PingThingHome> {
  final NetworkService _networkService = NetworkService();
  Map<String, dynamic>? _networkData;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchNetworkStats();
  }

  Future<void> _fetchNetworkStats() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _networkService.getNetworkStats();
      setState(() {
        _networkData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ping Thing'),
        elevation: 2,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          'Error',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _fetchNetworkStats,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _networkData == null
                  ? const Center(child: Text('No data available'))
                  : RefreshIndicator(
                      onRefresh: _fetchNetworkStats,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _buildInfoSection(
                            'Mobile Data',
                            Icons.signal_cellular_alt,
                            Colors.blue,
                            [
                              _buildDataRow('Received', _formatBytes(_networkData!['mobileRx'] ?? 0)),
                              _buildDataRow('Sent', _formatBytes(_networkData!['mobileTx'] ?? 0)),
                              _buildDataRow(
                                'Total',
                                _formatBytes((_networkData!['mobileRx'] ?? 0) + (_networkData!['mobileTx'] ?? 0)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildInfoSection(
                            'WiFi Data',
                            Icons.wifi,
                            Colors.green,
                            [
                              _buildDataRow('Received', _formatBytes(_networkData!['wifiRx'] ?? 0)),
                              _buildDataRow('Sent', _formatBytes(_networkData!['wifiTx'] ?? 0)),
                              _buildDataRow(
                                'Total',
                                _formatBytes((_networkData!['wifiRx'] ?? 0) + (_networkData!['wifiTx'] ?? 0)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildInfoSection(
                            'Total Data Usage',
                            Icons.data_usage,
                            Colors.orange,
                            [
                              _buildDataRow(
                                'All Networks',
                                _formatBytes(
                                  (_networkData!['mobileRx'] ?? 0) +
                                      (_networkData!['mobileTx'] ?? 0) +
                                      (_networkData!['wifiRx'] ?? 0) +
                                      (_networkData!['wifiTx'] ?? 0),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Pull down to refresh',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        shape: CircleBorder(),
        onPressed: _fetchNetworkStats,
        tooltip: 'Refresh',
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildInfoSection(String title, IconData icon, Color color, List<Widget> children) {
    return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}