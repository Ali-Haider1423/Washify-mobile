import 'package:flutter/material.dart';
import '../theme.dart';

class GradientHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? child;
  final double height;
  final Widget? trailing;
  final VoidCallback? onBack;
  final double? bottomPadding;
  final double? titleFontSize;
  final String? location;

  const GradientHeader({
    Key? key,
    required this.title,
    this.subtitle,
    this.child,
    this.height = 280,
    this.trailing,
    this.onBack,
    this.bottomPadding,
    this.titleFontSize,
    this.location,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: WashifyColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0), // Reduced vertical padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (onBack != null)
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: onBack,
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  if (subtitle != null)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: onBack != null ? 12.0 : 0),
                        child: Text(
                          subtitle!,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  if (trailing != null) trailing!,
                ],
              ),
              if (subtitle != null) SizedBox(height: 4),
              if (subtitle != null) // Location icon row logic was here usually, simplified for generic header
                Row(
                  children: [
                    if(onBack == null) ...[ // Only show location/welcome if not a back-nav header
                         Icon(Icons.location_on, color: Colors.white, size: 16),
                         SizedBox(width: 4),
                         Text(location ?? 'University Road, NY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ]
                  ],
                ),
              Spacer(),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: titleFontSize ?? 32,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
              SizedBox(height: bottomPadding ?? (height > 200 ? 40 : 16)), // Dynamic or custom spacing
            ],
          ),
        ),
      ),
    );
  }
}
