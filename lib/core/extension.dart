import 'package:flutter/material.dart';

extension BuildContextExt on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => theme.colorScheme;
  Brightness get brightness => theme.brightness;
  bool get isDark => brightness == Brightness.dark;
  TextTheme get textTheme => theme.textTheme;
  Color? get textColor => theme.textTheme.bodyMedium?.color;
  Size get screenSize => MediaQuery.sizeOf(this);
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  EdgeInsets get viewInsets => MediaQuery.viewInsetsOf(this);
  EdgeInsets get padding => MediaQuery.viewPaddingOf(this);
}

extension WidgetExt on Widget {
  Widget roundedEllipseCorner(double radius) => PhysicalShape(
    clipBehavior: Clip.hardEdge,
    clipper: ShapeBorderClipper(
      shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(radius)),
    ),
    color: Colors.transparent,
    child: this,
  );
}
