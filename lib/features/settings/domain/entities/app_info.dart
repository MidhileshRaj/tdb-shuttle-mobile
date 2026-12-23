/// The installed build, shown under About.
final class AppInfo {
  const AppInfo({required this.version, required this.buildNumber});

  final String version;
  final String buildNumber;

  /// e.g. `1.0.0 (build 1)`.
  String get label =>
      buildNumber.isEmpty ? version : '$version (build $buildNumber)';

  @override
  bool operator ==(Object other) =>
      other is AppInfo &&
      other.version == version &&
      other.buildNumber == buildNumber;

  @override
  int get hashCode => Object.hash(version, buildNumber);
}
