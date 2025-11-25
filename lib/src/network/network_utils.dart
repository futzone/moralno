import 'dart:io';
import 'package:network_info_plus/network_info_plus.dart';

class NetworkUtils {
  static final NetworkInfo _networkInfo = NetworkInfo();

  /// Get the device's local IP address
  static Future<String?> getLocalIpAddress() async {
    try {
      final wifiIP = await _networkInfo.getWifiIP();
      return wifiIP;
    } catch (e) {
      print('Error getting IP address: $e');
      return null;
    }
  }

  /// Validate IP address format
  static bool isValidIpAddress(String ip) {
    final ipRegex = RegExp(
      r'^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$',
    );
    return ipRegex.hasMatch(ip);
  }

  /// Check if a port is available
  static Future<bool> isPortAvailable(int port) async {
    try {
      final server = await ServerSocket.bind(InternetAddress.anyIPv4, port);
      await server.close();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get an available port starting from the given port
  static Future<int> getAvailablePort({int startPort = 8080}) async {
    int port = startPort;
    while (port < 65535) {
      if (await isPortAvailable(port)) {
        return port;
      }
      port++;
    }
    throw Exception('No available ports found');
  }
}
