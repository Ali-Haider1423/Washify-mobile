import 'package:flutter/material.dart';
import '../theme.dart';

class GradientHeader extends StatefulWidget {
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
  _GradientHeaderState createState() => _GradientHeaderState();
}

class _GradientHeaderState extends State<GradientHeader> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Alignment> _beginAlign;
  late Animation<Alignment> _endAlign;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2500), // Speed up (2.5s)
    )..repeat(reverse: true);

    _beginAlign = AlignmentTween(
      begin: Alignment.topLeft,
      end: Alignment.topRight,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _endAlign = AlignmentTween(
      begin: Alignment.bottomRight,
      end: Alignment.bottomLeft,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          height: widget.height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00C6FF), Color(0xFF0072FF)], // More vibrant Blue/Cyan
              begin: _beginAlign.value,
              end: _endAlign.value,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (widget.onBack != null)
                        IconButton(
                          icon: Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: widget.onBack,
                          padding: EdgeInsets.zero,
                          constraints: BoxConstraints(),
                        ),
                      if (widget.subtitle != null)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: widget.onBack != null ? 12.0 : 0),
                            child: Text(
                              widget.subtitle!,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      if (widget.trailing != null) widget.trailing!,
                    ],
                  ),
                  if (widget.subtitle != null) SizedBox(height: 4),
                  if (widget.subtitle != null)
                    Row(
                      children: [
                        if(widget.onBack == null) ...[
                             Icon(Icons.location_on, color: Colors.white, size: 16),
                             SizedBox(width: 4),
                             Text(widget.location ?? 'University Road, NY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ]
                      ],
                    ),
                  Spacer(),
                  Text(
                    widget.title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: widget.titleFontSize ?? 32,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(height: widget.bottomPadding ?? (widget.height > 200 ? 40 : 16)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
