import 'package:flutter/services.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';

/// Opens this app's page in the phone's settings through a small platform
/// channel (`MainActivity.kt`, `AppDelegate.swift`), without a plugin.
///
/// Lives in the composition root because it needs Flutter services, which
/// the data layer may not import.
final class MethodChannelSystemSettings implements SystemSettings {
  const MethodChannelSystemSettings();

  static const MethodChannel channel = MethodChannel('tdbshuttle/system');

  @override
  Future<bool> openAppSettings() async {
    try {
      return await channel.invokeMethod<bool>('openAppSettings') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
