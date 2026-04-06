import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ErrorSupportPage extends StatelessWidget {
  final String? message;

  const ErrorSupportPage({
    super.key,
    this.message,
  });

  static const String supportEmail = 'fictilecore@gmail.com';
  static const String phone1 = '+91 94820 02071';
  static const String phone2 = '+91 93530 03316';

  @override
  Widget build(BuildContext context) {
    final bool isTablet = MediaQuery.of(context).size.width >= 720;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 48 : 24,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ❌ Error Icon
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: Colors.redAccent,
                  size: 42,
                ),
              ),

              const SizedBox(height: 20),

              // Title
              Text(
                'Something went wrong',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 22 : 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 10),

              // Optional message
              Text(
                message ??
                    'We were unable to load the data at this moment.\nPlease contact support for assistance.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isTablet ? 14 : 13,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 28),

              // Contact Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  children: [
                    _contactRow(
                      icon: Icons.email_outlined,
                      label: supportEmail,
                      onTap: () => _launchEmail(),
                    ),
                    const Divider(height: 20),
                    _contactRow(
                      icon: Icons.call_outlined,
                      label: phone1,
                      onTap: () => _launchPhone(phone1),
                    ),
                    const SizedBox(height: 8),
                    _contactRow(
                      icon: Icons.call_outlined,
                      label: phone2,
                      onTap: () => _launchPhone(phone2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contactRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.blueGrey),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(
              Icons.open_in_new,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: 'subject=Support Request - Factory App',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri(
      scheme: 'tel',
      path: phone.replaceAll(' ', ''),
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
