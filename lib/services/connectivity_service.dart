import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';

class ConnectivityService {
  /// Check if device has internet connectivity
  static Future<bool> hasInternetConnection() async {
    try {
      debugPrint('🌐 Checking internet connectivity...');
      
      // Try to lookup Google's DNS
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        debugPrint('✅ Internet connection available');
        return true;
      }
      
      debugPrint('❌ No internet connection');
      return false;
    } on SocketException catch (e) {
      debugPrint('❌ Socket exception: $e');
      return false;
    } on TimeoutException catch (e) {
      debugPrint('❌ Timeout exception: $e');
      return false;
    } catch (e) {
      debugPrint('❌ Error checking connectivity: $e');
      return false;
    }
  }

  /// Check if a specific URL is reachable
  static Future<bool> canReachUrl(String url) async {
    try {
      debugPrint('🌐 Checking if URL is reachable: $url');
      
      final uri = Uri.parse(url);
      final result = await InternetAddress.lookup(uri.host)
          .timeout(const Duration(seconds: 5));
      
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        debugPrint('✅ URL is reachable');
        return true;
      }
      
      debugPrint('❌ URL is not reachable');
      return false;
    } catch (e) {
      debugPrint('❌ Error checking URL: $e');
      return false;
    }
  }
}
