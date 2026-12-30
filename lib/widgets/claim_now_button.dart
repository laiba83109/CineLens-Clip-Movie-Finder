import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

/// Seasonal Offer CTA with a soft pulse + shimmer “twinkle”.
class ClaimNowButton extends StatefulWidget {
  ClaimNowButton({
    super.key,
    required this.onTap,
    String? label,
    this.textColor = Colors.black,
    this.glowColor = const Color(0xFFFFCC00),
  }) : label = label ?? 'claim_now'.tr;

  final VoidCallback onTap;
  final String label;
  final Color textColor;
  final Color glowColor;

  @override
  State<ClaimNowButton> createState() => _ClaimNowButtonState();
}

class _ClaimNowButtonState extends State<ClaimNowButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final pulse = 1.0 + 0.055 * (1 - (2 * t - 1).abs());
          final glow = 0.25 + 0.55 * (0.5 + 0.5 * (1 - (2 * t - 1).abs()));

          return Transform.scale(
            scale: pulse,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: widget.glowColor.withValues(alpha: glow * 0.55),
                    blurRadius: 10 + 6 * glow,
                    spreadRadius: 0.5,
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: glow * 0.7),
                    blurRadius: 4,
                    spreadRadius: -1,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    widget.label,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: IgnorePointer(
                        child: Align(
                          alignment: Alignment(-1.4 + 2.8 * t, 0),
                          child: Container(
                            width: 28,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: 0.55),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
