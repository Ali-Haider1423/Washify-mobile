import 'package:flutter/material.dart';

class ModernCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color backgroundColor;
  final VoidCallback? onTap;
  final double borderRadius;

  final double? width;
  final double? height;

  const ModernCard({
    Key? key,
    required this.child,
    this.margin,
    this.padding,
    this.backgroundColor = Colors.white,
    this.onTap,
    this.borderRadius = 24.0,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          // Multi-layered shadow for depth
          BoxShadow(
            color: Colors.black.withOpacity(0.08), // Increased form 0.04
            blurRadius: 20,
            offset: Offset(0, 5),
          ),
           BoxShadow(
            color: Colors.black.withOpacity(0.05), // Increased from 0.02
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect( // Clip content to radius
        borderRadius: BorderRadius.circular(borderRadius),
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        child: content,
      );
    }

    return content;
  }
}
