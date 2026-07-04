import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Dart side of the native `flavor` MethodChannel.
///
/// The channel name (`flavor`) and method (`getFlavor`) must match the handler
/// registered in `ios/Runner/AppDelegate.swift`.
class FlavorChannel {
  static const MethodChannel _channel = MethodChannel('flavor');

  /// Asks the native side which build flavor the app was built with.
  ///
  /// Returns `'dev'` / `'prod'`, or `null` if the platform doesn't implement
  /// the channel (e.g. Android, or the value wasn't wired up).
  static Future<String?> getFlavor() async {
    try {
      final flavor = await _channel.invokeMethod<String>('getFlavor');
      debugPrint('::: native flavor = $flavor');
      return flavor;
    } on PlatformException catch (e) {
      debugPrint('::: flavor channel error: ${e.message}');
      return null;
    } on MissingPluginException {
      debugPrint('::: flavor channel not implemented on this platform');
      return null;
    }
  }
}
