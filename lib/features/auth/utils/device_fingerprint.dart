import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

abstract final class DeviceFingerprint {
  static String build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final fingerprint = <String, dynamic>{
      'screenResolution': '${size.width.toInt()}x${size.height.toInt()}',
      'timezoneOffset': DateTime.now().timeZoneOffset.inMinutes,
      'userAgent': _userAgent(),
      'language': Platform.localeName,
    };

    return jsonEncode(fingerprint);
  }

  static String _userAgent() {
    if (kIsWeb) {
      return 'Flutter/Web';
    }

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'Flutter/Android',
      TargetPlatform.iOS => 'Flutter/iOS',
      _ => 'Flutter/${defaultTargetPlatform.name}',
    };
  }
}
