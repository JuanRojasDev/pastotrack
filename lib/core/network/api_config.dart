import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl {
    final override = dotenv.env['PASTO_API_BASE_URL']?.trim();
    if (override != null && override.isNotEmpty) {
      return override;
    }
    return '';
  }

  static String get docsUrl => '${baseUrl}/docs';
}
