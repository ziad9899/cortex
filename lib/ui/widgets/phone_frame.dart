import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Wraps the app in a centered 402×874 phone shell on wide screens.
/// On narrow viewports (real phones, mobile browsers) the wrapper is a no-op
/// and the app goes edge-to-edge.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const double _frameWidth = 402;
  static const double _frameHeight = 874;
  static const double _breakpoint = 600;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Only wrap on roomy non-mobile viewports; native runs stay full-screen.
    final shouldFrame = kIsWeb &&
        size.width >= _breakpoint &&
        size.height >= _frameHeight + 32;

    if (!shouldFrame) return child;

    return Container(
      color: const Color(0xFF0A0A0A),
      alignment: Alignment.center,
      child: SizedBox(
        width: _frameWidth,
        height: _frameHeight,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(48),
          child: Stack(
            children: [
              Container(color: Colors.black),
              Positioned.fill(child: child),
              // dynamic-island stub
              Positioned(
                top: 11,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 126,
                    height: 37,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              // home indicator
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 139,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              ),
              // outer hairline + drop shadow are painted by the parent so they
              // don't get clipped by the ClipRRect.
            ],
          ),
        ),
      ),
    );
  }
}

/// Outer ring/shadow drawn outside the clipped device so it doesn't get cropped.
class PhoneStage extends StatelessWidget {
  const PhoneStage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final shouldFrame = kIsWeb &&
        size.width >= PhoneFrame._breakpoint &&
        size.height >= PhoneFrame._frameHeight + 32;

    if (!shouldFrame) return PhoneFrame(child: child);

    return Container(
      color: const Color(0xFF0A0A0A),
      alignment: Alignment.center,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(48),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 80,
              offset: const Offset(0, 40),
            ),
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.06),
              blurRadius: 0,
              spreadRadius: 0.5,
            ),
          ],
        ),
        child: PhoneFrame(child: child),
      ),
    );
  }
}
