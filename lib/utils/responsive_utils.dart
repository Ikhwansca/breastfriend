import 'package:flutter/material.dart';

/// Responsive utility class for handling different screen sizes
class ResponsiveUtils {
  static late MediaQueryData _mediaQueryData;
  static late double screenWidth;
  static late double screenHeight;
  static late double blockSizeHorizontal;
  static late double blockSizeVertical;
  static late double safeAreaHorizontal;
  static late double safeAreaVertical;
  static late double safeBlockHorizontal;
  static late double safeBlockVertical;
  static late double textScaleFactor;

  /// Initialize responsive values - call this in build method
  static void init(BuildContext context) {
    _mediaQueryData = MediaQuery.of(context);
    screenWidth = _mediaQueryData.size.width;
    screenHeight = _mediaQueryData.size.height;
    blockSizeHorizontal = screenWidth / 100;
    blockSizeVertical = screenHeight / 100;
    textScaleFactor = _mediaQueryData.textScaler.scale(1.0).clamp(0.8, 1.2);

    final safeAreaPadding = _mediaQueryData.padding;
    safeAreaHorizontal = safeAreaPadding.left + safeAreaPadding.right;
    safeAreaVertical = safeAreaPadding.top + safeAreaPadding.bottom;
    safeBlockHorizontal = (screenWidth - safeAreaHorizontal) / 100;
    safeBlockVertical = (screenHeight - safeAreaVertical) / 100;
  }

  /// Check if device is tablet (width >= 600)
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 600;
  }

  /// Check if device is in landscape mode
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }

  /// Check if device is small phone (width < 360)
  static bool isSmallPhone(BuildContext context) {
    return MediaQuery.of(context).size.width < 360;
  }

  /// Get responsive font size
  static double getResponsiveText(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) {
      return baseSize * 0.85; // Small phones
    } else if (width < 400) {
      return baseSize * 0.95; // Medium phones
    } else if (width < 600) {
      return baseSize; // Large phones
    } else if (width < 900) {
      return baseSize * 1.1; // Small tablets
    } else {
      return baseSize * 1.2; // Large tablets
    }
  }

  /// Get responsive icon size
  static double getResponsiveIcon(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) {
      return baseSize * 0.85;
    } else if (width < 400) {
      return baseSize * 0.95;
    } else if (width < 600) {
      return baseSize;
    } else if (width < 900) {
      return baseSize * 1.15;
    } else {
      return baseSize * 1.3;
    }
  }

  /// Get responsive padding
  static double getResponsivePadding(BuildContext context, double basePadding) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) {
      return basePadding * 0.8;
    } else if (width < 400) {
      return basePadding * 0.9;
    } else if (width < 600) {
      return basePadding;
    } else if (width < 900) {
      return basePadding * 1.2;
    } else {
      return basePadding * 1.5;
    }
  }

  /// Get responsive height
  static double getResponsiveHeight(BuildContext context, double baseHeight) {
    final height = MediaQuery.of(context).size.height;
    if (height < 600) {
      return baseHeight * 0.8; // Small screens
    } else if (height < 700) {
      return baseHeight * 0.9;
    } else if (height < 800) {
      return baseHeight;
    } else if (height < 1000) {
      return baseHeight * 1.1;
    } else {
      return baseHeight * 1.2; // Large tablets
    }
  }

  /// Get responsive width
  static double getResponsiveWidth(BuildContext context, double baseWidth) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) {
      return baseWidth * 0.85;
    } else if (width < 400) {
      return baseWidth * 0.95;
    } else if (width < 600) {
      return baseWidth;
    } else if (width < 900) {
      return baseWidth * 1.2;
    } else {
      return baseWidth * 1.4;
    }
  }

  /// Get responsive spacing (for SizedBox heights/widths)
  static double getResponsiveSpacing(BuildContext context, double baseSpacing) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final smallestDimension = width < height ? width : height;

    if (smallestDimension < 360) {
      return baseSpacing * 0.7;
    } else if (smallestDimension < 400) {
      return baseSpacing * 0.85;
    } else if (smallestDimension < 600) {
      return baseSpacing;
    } else {
      return baseSpacing * 1.2;
    }
  }

  /// Get responsive button height
  static double getResponsiveButtonHeight(BuildContext context, {double baseHeight = 50}) {
    final height = MediaQuery.of(context).size.height;
    if (height < 600) {
      return baseHeight * 0.85;
    } else if (height < 800) {
      return baseHeight;
    } else {
      return baseHeight * 1.1;
    }
  }

  /// Get responsive container width (percentage of screen)
  static double getContainerWidth(BuildContext context, {double percentage = 0.9}) {
    return MediaQuery.of(context).size.width * percentage;
  }

  /// Get responsive container height (percentage of screen)
  static double getContainerHeight(BuildContext context, {double percentage = 0.5}) {
    return MediaQuery.of(context).size.height * percentage;
  }

  /// Get responsive image size
  static double getResponsiveImageSize(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) {
      return baseSize * 0.7;
    } else if (width < 400) {
      return baseSize * 0.85;
    } else if (width < 600) {
      return baseSize;
    } else if (width < 900) {
      return baseSize * 1.3;
    } else {
      return baseSize * 1.5;
    }
  }

  /// Get responsive border radius
  static double getResponsiveBorderRadius(BuildContext context, double baseRadius) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) {
      return baseRadius * 0.8;
    } else if (width < 600) {
      return baseRadius;
    } else {
      return baseRadius * 1.2;
    }
  }

  /// Get number of grid columns based on screen width
  static int getGridColumns(BuildContext context, {int phoneColumns = 2, int tabletColumns = 3, int desktopColumns = 4}) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) {
      return phoneColumns;
    } else if (width < 900) {
      return tabletColumns;
    } else {
      return desktopColumns;
    }
  }

  /// Get responsive EdgeInsets
  static EdgeInsets getResponsiveEdgeInsets(BuildContext context, {
    double horizontal = 16,
    double vertical = 8,
  }) {
    return EdgeInsets.symmetric(
      horizontal: getResponsivePadding(context, horizontal),
      vertical: getResponsivePadding(context, vertical),
    );
  }

  /// Get responsive symmetric padding widget
  static EdgeInsets getSymmetricPadding(BuildContext context, {
    double horizontal = 16,
    double vertical = 16,
  }) {
    final width = MediaQuery.of(context).size.width;
    double multiplier = 1.0;

    if (width < 360) {
      multiplier = 0.75;
    } else if (width < 400) {
      multiplier = 0.9;
    } else if (width >= 600) {
      multiplier = 1.2;
    }

    return EdgeInsets.symmetric(
      horizontal: horizontal * multiplier,
      vertical: vertical * multiplier,
    );
  }
}

/// Extension methods for easier responsive sizing
extension ResponsiveExtension on num {
  /// Responsive width based on screen percentage
  double sw(BuildContext context) => MediaQuery.of(context).size.width * (this / 100);

  /// Responsive height based on screen percentage
  double sh(BuildContext context) => MediaQuery.of(context).size.height * (this / 100);

  /// Responsive font size
  double sp(BuildContext context) => ResponsiveUtils.getResponsiveText(context, toDouble());

  /// Responsive padding
  double rp(BuildContext context) => ResponsiveUtils.getResponsivePadding(context, toDouble());

  /// Responsive spacing
  double rs(BuildContext context) => ResponsiveUtils.getResponsiveSpacing(context, toDouble());
}
