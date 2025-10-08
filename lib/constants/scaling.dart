import 'package:flutter/material.dart';

enum DeviceType { phone, tablet, desktop }

class ScalingUtil {
  late double _screenWidth;
  late double _screenHeight;
  late double _scaleFactor;
  late DeviceType _deviceType;

  void init(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    _screenWidth = mediaQuery.size.width;
    _screenHeight = mediaQuery.size.height;

    if (_screenWidth < 600) {
      _deviceType = DeviceType.phone;
      _scaleFactor = 1.0;
    } else if (_screenWidth < 1200) {
      _deviceType = DeviceType.tablet;
      _scaleFactor = 1.2;
    } else {
      _deviceType = DeviceType.desktop;
      _scaleFactor = 1.5;
    }
  }

  DeviceType getDeviceType() => _deviceType;

  double constrainWidth({double maxWidth = 800}) {
    return _screenWidth > maxWidth ? maxWidth : _screenWidth;
  }

  double fontSize(double size) {
    return size * _scaleFactor;
  }

  double iconSize(double size) {
    return size * _scaleFactor;
  }

  EdgeInsets padding({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) {
    return EdgeInsets.only(
      left: left * _scaleFactor,
      top: top * _scaleFactor,
      right: right * _scaleFactor,
      bottom: bottom * _scaleFactor,
    );
  }

  EdgeInsets symmetricPadding({
    double horizontal = 0,
    double vertical = 0,
  }) {
    return EdgeInsets.symmetric(
      horizontal: horizontal * _scaleFactor,
      vertical: vertical * _scaleFactor,
    );
  }

  double radius(double radius) {
    return radius * _scaleFactor;
  }
}