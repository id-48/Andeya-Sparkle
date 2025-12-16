import 'dart:convert';

class JwtUtils {
  /// Check if JWT token is expired
  static bool isTokenExpired(String token) {
    try {
      // Split the JWT token into parts
      final parts = token.split('.');
      if (parts.length != 3) {
        return true; // Invalid token format
      }

      // Decode the payload (second part)
      final payload = parts[1];
      
      // Add padding if needed
      final paddedPayload = payload.padRight(payload.length + (4 - payload.length % 4) % 4, '=');
      
      // Decode base64
      final decodedBytes = base64Url.decode(paddedPayload);
      final decodedPayload = utf8.decode(decodedBytes);
      
      // Parse JSON
      final Map<String, dynamic> payloadMap = json.decode(decodedPayload);
      
      // Check if token has expiration claim
      if (!payloadMap.containsKey('exp')) {
        return true; // No expiration claim
      }
      
      // Get expiration timestamp
      final exp = payloadMap['exp'] as int;
      final currentTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      // Check if token is expired
      return currentTime >= exp;
    } catch (e) {
      // If any error occurs during parsing, consider token as expired
      return true;
    }
  }

  /// Check if JWT token is valid (not expired and properly formatted)
  static bool isTokenValid(String token) {
    if (token.isEmpty) return false;
    return !isTokenExpired(token);
  }

  /// Get token expiration time
  static DateTime? getTokenExpiration(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = parts[1];
      final paddedPayload = payload.padRight(payload.length + (4 - payload.length % 4) % 4, '=');
      
      final decodedBytes = base64Url.decode(paddedPayload);
      final decodedPayload = utf8.decode(decodedBytes);
      
      final Map<String, dynamic> payloadMap = json.decode(decodedPayload);
      
      if (!payloadMap.containsKey('exp')) return null;
      
      final exp = payloadMap['exp'] as int;
      return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    } catch (e) {
      return null;
    }
  }
}
