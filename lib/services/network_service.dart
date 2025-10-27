import 'package:flutter/services.dart';

class NetworkService {
  static const MethodChannel _channel = MethodChannel('com.example.ping_thing/network_stats');

  /// Fetches network statistics from native Android side
  /// Returns a map containing mobile and WiFi data usage
  Future<Map<String, dynamic>> getNetworkStats() async {
    try {
      final Map<dynamic, dynamic> result = await _channel.invokeMethod('getNetworkStats');
      
      // Convert dynamic map to String, dynamic map
      return {
        'mobileRx': result['mobileRx'] ?? 0,
        'mobileTx': result['mobileTx'] ?? 0,
        'wifiRx': result['wifiRx'] ?? 0,
        'wifiTx': result['wifiTx'] ?? 0,
      };
    } on PlatformException catch (e) {
      throw Exception('Failed to get network stats: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Checks if the app has usage stats permission
  Future<bool> hasPermission() async {
    try {
      final bool result = await _channel.invokeMethod('hasPermission');
      return result;
    } on PlatformException catch (e) {
      throw Exception('Failed to check permission: ${e.message}');
    }
  }

  /// Opens the usage access settings page
  Future<void> requestPermission() async {
    try {
      await _channel.invokeMethod('requestPermission');
    } on PlatformException catch (e) {
      throw Exception('Failed to request permission: ${e.message}');
    }
  }
}