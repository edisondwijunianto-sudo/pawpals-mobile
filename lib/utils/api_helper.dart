import 'package:flutter/foundation.dart' show kIsWeb;

String getBaseUrl() {
  if (kIsWeb) return 'http://localhost/api_pawpals';
  return 'http://10.0.2.2/api_pawpals';  // ✅ Ini untuk emulator Android
}