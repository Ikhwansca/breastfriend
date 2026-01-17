import 'package:flutter/material.dart';
import 'package:breastfriend/utils/responsive_utils.dart';

class RegistrationProgressBar extends StatelessWidget {
  final int currentStep; // 1, 2, 3, or 4
  final int totalSteps;

  const RegistrationProgressBar({
    super.key,
    required this.currentStep,
    this.totalSteps = 4,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    // Responsive sizing
    final circleSize = ResponsiveUtils.getResponsiveIcon(context, isSmallScreen ? 28 : 32);
    final lineHeight = ResponsiveUtils.getResponsiveIcon(context, 3);
    final fontSize = ResponsiveUtils.getResponsiveText(context, isSmallScreen ? 12 : 14);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.getResponsivePadding(context, 8),
          vertical: ResponsiveUtils.getResponsivePadding(context, 8),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isSmallScreen ? 200 : 250,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: List.generate(totalSteps * 2 - 1, (index) {
              // Even indexes are circles, odd indexes are lines
              if (index.isEven) {
                final stepNumber = (index ~/ 2) + 1;
                return _buildStepCircle(
                  stepNumber: stepNumber,
                  isCompleted: stepNumber < currentStep,
                  isCurrent: stepNumber == currentStep,
                  circleSize: circleSize,
                  fontSize: fontSize,
                );
              } else {
                final beforeStep = (index ~/ 2) + 1;
                return _buildConnectorLine(
                  isCompleted: beforeStep < currentStep,
                  lineHeight: lineHeight,
                );
              }
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildStepCircle({
    required int stepNumber,
    required bool isCompleted,
    required bool isCurrent,
    required double circleSize,
    required double fontSize,
  }) {
    Color backgroundColor;
    Color borderColor;
    Color textColor;
    IconData? icon;

    if (isCompleted) {
      backgroundColor = const Color(0xFFD04868);
      borderColor = const Color(0xFFD04868);
      textColor = Colors.white;
      icon = Icons.check;
    } else if (isCurrent) {
      backgroundColor = Colors.white;
      borderColor = const Color(0xFFD04868);
      textColor = const Color(0xFFD04868);
    } else {
      backgroundColor = Colors.white;
      borderColor = Colors.grey.shade400;
      textColor = Colors.grey.shade400;
    }

    return Container(
      width: circleSize,
      height: circleSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: const Color(0xFFD04868).withAlpha(51),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Center(
        child: isCompleted
            ? Icon(
                icon,
                color: textColor,
                size: fontSize,
              )
            : Text(
                '$stepNumber',
                style: TextStyle(
                  color: textColor,
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildConnectorLine({
    required bool isCompleted,
    required double lineHeight,
  }) {
    return Expanded(
      child: Container(
        height: lineHeight,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: isCompleted ? const Color(0xFFD04868) : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(lineHeight / 2),
        ),
      ),
    );
  }
}
