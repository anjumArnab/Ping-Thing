import 'package:flutter/material.dart';
import '../services/network_service.dart';

class PingThingHome extends StatefulWidget {
  const PingThingHome({super.key});

  @override
  State<PingThingHome> createState() => _PingThingHomeState();
}

class _PingThingHomeState extends State<PingThingHome> with WidgetsBindingObserver {
  final NetworkService _networkService = NetworkService();
  Map<String, dynamic>? _networkData;
  bool _isLoading = false;
  bool _needsPermission = false;
  bool _returningFromPermissionSettings = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fetchNetworkStats();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _returningFromPermissionSettings) {
      _returningFromPermissionSettings = false;
      _fetchNetworkStats();
    }
  }

  Future<void> _fetchNetworkStats() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _needsPermission = false;
    });

    try {
      if (!await _networkService.hasPermission()) {
        if (!mounted) return;
        setState(() {
          _needsPermission = true;
          _isLoading = false;
        });
        return;
      }

      final data = await _networkService.getNetworkStats();
      if (!mounted) return;
      setState(() {
        _networkData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _openUsageAccessSettings() async {
    try {
      _returningFromPermissionSettings = true;
      await _networkService.requestPermission();
    } catch (e) {
      _returningFromPermissionSettings = false;
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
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
          : _needsPermission
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.security, size: 64, color: Colors.orange),
                        const SizedBox(height: 16),
                        Text(
                          'Usage access required',
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Allow Ping Thing in Android Settings to read device network usage. '
                          'After enabling access, return here and the stats will load automatically.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _openUsageAccessSettings,
                          icon: const Icon(Icons.settings),
                          label: const Text('Open Usage Access settings'),
                        ),
                      ],
                    ),
                  ),
                )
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
