import 'package:flutter/material.dart';
import 'widgets/login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width >= 720;
    final isDesktop = size.width >= 1024;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFF8FAFC),
              const Color(0xFFF0F5FF),
              const Color(0xFFF9FAFB),
            ],
          ),
        ),
        child: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop ? 500 : isTablet ? 440 : 380,
                  maxHeight: size.height * 0.88,
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 36 : 24,
                    vertical: isTablet ? 44 : 32,
                  ),
                  child: _buildAnimatedCard(isTablet),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedCard(bool isTablet) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 40 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Card(
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isTablet ? 36 : 28),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 48 : 32,
            vertical: isTablet ? 52 : 40,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo – clean rainbow, no stroke, no shadow
              _buildLogo(isTablet),

              const SizedBox(height: 16),

              // Subtitle – slightly more elegant
              Text(
                'Manufacturing Operations Management',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 16 : 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade700,
                  letterSpacing: 0.6,
                ),
              ),

              const SizedBox(height: 48),

              // Login Form
              const LoginForm(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(bool isTablet) {
    final baseSize = isTablet ? 52.0 : 44.0;

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyle(
          fontFamily: 'Billabong',
          fontSize: baseSize,
          letterSpacing: 3.2,          // wider spacing = more elegant
          height: 1.05,                // slightly more breathing room
        ),
        children: const [
          TextSpan(text: 'C', style: TextStyle(color: Color(0xFF10B981))), // emerald green
          TextSpan(text: 'A', style: TextStyle(color: Color(0xFF14B8A6))), // teal
          TextSpan(text: 'S', style: TextStyle(color: Color(0xFFF59E0B))), // amber
          TextSpan(text: 'H', style: TextStyle(color: Color(0xFFEA580C))), // orange-red
          TextSpan(text: 'E', style: TextStyle(color: Color(0xFF6366F1))), // indigo
          TextSpan(text: 'W ', style: TextStyle(color: Color(0xFF3B82F6))), // blue
          TextSpan(text: 'M', style: TextStyle(color: Color(0xFF8B5CF6))), // purple
          TextSpan(text: 'O', style: TextStyle(color: Color(0xFFEC4899))), // pink
          TextSpan(text: 'M', style: TextStyle(color: Color(0xFFEF4444))), // soft red
        ],
      ),
    );
  }
}