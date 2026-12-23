import 'package:flutter/widgets.dart';

/// Whether [width] still fits [baseWidth] dp of normal-size content at the
/// user's text size. When it doesn't, layouts that put things side by side
/// put them one above the other instead, so nothing is clipped at the
/// largest font sizes.
///
/// Android 14+ scales large fonts less than small ones, so the factor is
/// taken at body text size (14), which is what these rows are mostly made
/// of.
bool fitsSideBySide(
  BuildContext context,
  double width, {
  required double baseWidth,
}) {
  const body = 14.0;
  final factor = MediaQuery.textScalerOf(context).scale(body) / body;
  return width >= baseWidth * factor;
}
