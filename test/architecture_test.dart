// Enforces the layer rules so a future change can't quietly couple
// business logic to Flutter, the backend, or the UI.
//
//   domain        -> dart:* , core/domain, own feature's domain
//   data          -> anything except presentation / Flutter UI
//   presentation  -> anything except data/ and api/ (goes through
//                    <feature>_dependencies.dart and the domain)
//   api (backend) -> dart:* and api/ only
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _package = 'package:tbd_shuttle_mobile/';
final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);
final _featureLayer = RegExp(
  r'^lib/features/([^/]+)/(domain|data|presentation)/',
);

void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  String rel(File f) => f.path.replaceAll(r'\', '/');

  String? internalPath(String uri) =>
      uri.startsWith(_package) ? 'lib/${uri.substring(_package.length)}' : null;

  List<String> directivesOf(File f) => [
    for (final m in _directive.allMatches(f.readAsStringSync())) m.group(1)!,
  ];

  test('the rules have something to check', () {
    expect(files.where((f) => rel(f).contains('/domain/')), isNotEmpty);
    expect(files.where((f) => rel(f).contains('/data/')), isNotEmpty);
    expect(files.where((f) => rel(f).contains('/presentation/')), isNotEmpty);
  });

  test('lib uses package imports only', () {
    final violations = <String>[
      // gen-l10n writes relative imports between its own generated files
      // and has no option to change that.
      for (final f in files.where((f) => !rel(f).contains('/generated/')))
        for (final uri in directivesOf(f))
          if (!uri.startsWith('dart:') && !uri.startsWith('package:'))
            '${rel(f)} -> $uri',
    ];
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('layer dependencies point inwards', () {
    final violations = <String>[];

    for (final f in files) {
      final path = rel(f);
      final match = _featureLayer.firstMatch(path);
      final feature = match?.group(1);
      final layer =
          match?.group(2) ??
          switch (path) {
            _ when path.startsWith('lib/core/domain/') => 'domain',
            _ when path.startsWith('lib/core/data/') => 'data',
            _ when path.startsWith('lib/core/presentation/') => 'presentation',
            _ when path.startsWith('lib/api/') => 'api',
            _ => null,
          };
      if (layer == null) continue;

      for (final uri in directivesOf(f)) {
        if (uri.startsWith('dart:')) continue;
        final target = internalPath(uri);

        final allowed = switch (layer) {
          'domain' =>
            target != null &&
                (target.startsWith('lib/core/domain/') ||
                    (feature != null &&
                        target.startsWith('lib/features/$feature/domain/'))),
          'data' =>
            !uri.startsWith('package:flutter/') &&
                !uri.startsWith('package:flutter_bloc/') &&
                !uri.startsWith('package:bloc/') &&
                !(target?.contains('/presentation/') ?? false),
          'presentation' =>
            target == null ||
                !(target.startsWith('lib/api/') ||
                    target.startsWith('lib/core/data/') ||
                    _featureLayer.firstMatch(target)?.group(2) == 'data'),
          'api' => target != null && target.startsWith('lib/api/'),
          _ => true,
        };
        if (!allowed) violations.add('[$layer] $path -> $uri');
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
