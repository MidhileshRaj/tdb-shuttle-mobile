import 'package:package_info_plus/package_info_plus.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/entities/app_info.dart';
import 'package:tbd_shuttle_mobile/features/settings/domain/repositories/settings_ports.dart';

/// Reads the version from the installed package (`pubspec.yaml` `version`).
final class PackageInfoAppInfoSource implements AppInfoSource {
  const PackageInfoAppInfoSource();

  @override
  Future<AppInfo?> load() async {
    final info = await PackageInfo.fromPlatform();
    if (info.version.isEmpty) return null;
    return AppInfo(version: info.version, buildNumber: info.buildNumber);
  }
}
