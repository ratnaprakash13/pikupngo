import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentRoute: '/privacy'),
      endDrawer: const MobileDrawer(currentRoute: '/privacy'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: ResponsiveContainer(
                maxWidth: 900,
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkNavy.withOpacity(0.08),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Back Button
                      TextButton.icon(
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            Navigator.pushNamed(context, '/home');
                          }
                        },
                        icon: const Icon(Icons.arrow_back, color: AppColors.primary),
                        label: const Text(
                          'Back',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Title
                      const Text(
                        'Privacy Policy',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Last Updated: April 20, 2026',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                      const Divider(height: 32, thickness: 1),

                      // 1. Information We Collect
                      _buildSectionTitle('1. Information We Collect'),
                      _buildBodyText('Pikup N Go ("we," "our," or "us") collects the following information:'),
                      _buildBulletPoint('Account Information: Name, email address, phone number'),
                      _buildBulletPoint('Order Information: Pickup location, order details, payment information'),
                      _buildBulletPoint('Technical Data: IP address, device type, browser information'),
                      _buildBulletPoint('Authentication Data: One-time passwords (OTPs) for login verification'),
                      const SizedBox(height: 24),

                      // 2. How We Use Your Information
                      _buildSectionTitle('2. How We Use Your Information'),
                      _buildBodyText('We use your information solely for:'),
                      _buildBulletPoint('Sending OTP codes for secure login and password reset'),
                      _buildBulletPoint('Providing order confirmations and pickup notifications'),
                      _buildBulletPoint('Sending invoices and payment receipts'),
                      _buildBulletPoint('Improving our application performance and security'),
                      const SizedBox(height: 12),
                      // Highlight Box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(8),
                          border: const Border(
                            left: BorderSide(color: AppColors.primary, width: 4),
                          ),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.email_outlined, color: AppColors.primary, size: 20),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Email Notice: We only send transactional emails (OTPs, order confirmations, receipts). We NEVER send marketing or promotional emails.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.darkText,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 3. Data Storage & Security
                      _buildSectionTitle('3. Data Storage & Security'),
                      _buildBodyText('We implement industry-standard security measures including:'),
                      _buildBulletPoint('AES-256 encryption for sensitive data'),
                      _buildBulletPoint('HTTPS/TLS for all data transmission'),
                      _buildBulletPoint('Regular security audits'),
                      _buildBulletPoint('Access controls and authentication protocols'),
                      const SizedBox(height: 24),

                      // 4. Your Rights
                      _buildSectionTitle('4. Your Rights'),
                      _buildBodyText('You have the right to:'),
                      _buildBulletPoint('Access your personal data'),
                      _buildBulletPoint('Request correction of inaccurate data'),
                      _buildBulletPoint('Request deletion of your account and associated data'),
                      _buildBulletPoint('Opt-out of non-essential communications'),
                      const SizedBox(height: 8),
                      _buildBodyText('To exercise these rights, contact us at: shippings@pikupngo.com'),
                      const SizedBox(height: 24),

                      // 5. Data Retention
                      _buildSectionTitle('5. Data Retention'),
                      _buildBodyText('We retain your data only as long as necessary:'),
                      _buildBulletPoint('Account data: Until you delete your account'),
                      _buildBulletPoint('Order history: 24 months for tax/legal purposes'),
                      _buildBulletPoint('OTP logs: 30 days for security auditing'),
                      const SizedBox(height: 24),

                      // 6. Cookies & Tracking
                      _buildSectionTitle('6. Cookies & Tracking'),
                      _buildBodyText('We use essential cookies only for:'),
                      _buildBulletPoint('Authentication and session management'),
                      _buildBulletPoint('Security and fraud prevention'),
                      const SizedBox(height: 8),
                      _buildBodyText('We do not use tracking pixels, analytics cookies, or third-party trackers.'),
                      const SizedBox(height: 24),

                      // 7. Contact Us
                      _buildSectionTitle('7. Contact Us'),
                      _buildBodyText('For privacy concerns or data requests:'),
                      _buildBulletPoint('Email: shippings@pikupngo.com'),
                      const SizedBox(height: 32),

                      // Footer note
                      const Divider(height: 1, thickness: 1),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'By using Pickup Application, you agree to this Privacy Policy.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Footer(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.darkText,
        ),
      ),
    );
  }

  Widget _buildBodyText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.secondaryText,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: CircleAvatar(radius: 3, backgroundColor: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.secondaryText,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
