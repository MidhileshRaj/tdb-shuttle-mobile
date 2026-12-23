import 'package:flutter/widgets.dart';

/// Whether [width] still fits [baseWidth] dp of normal-size content at the
/// user's text size. When it doesn't, layouts that put things side by side
/// put them one above the other instead, so nothing is clipped at the
/// largest font sizes.
bool fitsSideBySide(
  BuildContext context,
  double width, {
  required double baseWidth,
}) => width >= MediaQuery.textScalerOf(context).scale(baseWidth);
