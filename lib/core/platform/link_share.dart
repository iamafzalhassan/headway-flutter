import 'package:flutter/services.dart';

abstract final class LinkShare {
  static const MethodChannel _channel = MethodChannel('headway/share');

  static Future<bool> share(String link, String subject) async {
    try {
      return await _channel.invokeMethod<bool>('shareLink', {'link': link, 'subject': subject}) ?? false;
    } on PlatformException {
      return false;
    }
  }
}
