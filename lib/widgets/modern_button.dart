import 'package:flutter/material.dart';
import '../theme.dart';
import 'scale_button.dart';

class ModernButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;
  final Color? color;
  final bool isLoading;

  const ModernButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.color,
    this.isLoading = false,
    this.width = double.infinity,
    this.padding = const EdgeInsets.symmetric(vertical: 16),
  }) : super(key: key);

  final double? width;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    Color btnColor = color ?? WashifyColors.primary;
    
    return ScaleButton(
      onTap: isLoading ? null : onPressed,
      child: Container(
        width: width,
        padding: padding,
        decoration: BoxDecoration(
          color: btnColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            // Glowing shadow effect
             BoxShadow(
               color: btnColor.withOpacity(0.4),
               blurRadius: 20, 
               offset: Offset(0, 8)
             )
          ],
        ),
        child: Center(
          child: isLoading 
            ? SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                ],
                Text(
                  text, 
                  style: TextStyle(
                    color: Colors.white, 
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  )
                ),
              ],
            ),
        ),
      ),
    );
  }
}
