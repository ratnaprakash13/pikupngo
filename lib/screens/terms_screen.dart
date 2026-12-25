import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentRoute: '/terms'),
      endDrawer: const MobileDrawer(currentRoute: '/terms'),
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
                        'Terms of Service',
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

                      // 1. Acceptance of Terms
                      _buildSectionTitle('1. Acceptance of Terms'),
                      _buildBodyText(
                        'By accessing or using the Pickup Application ("Service"), you agree to be bound by these Terms of Service. If you disagree with any part of the terms, you may not access the Service.',
                      ),
                      const SizedBox(height: 24),

                      // 2. Description of Service
                      _buildSectionTitle('2. Description of Service'),
                      _buildBodyText('Pickup Application provides:'),
                      _buildBulletPoint('Order placement and pickup coordination'),
                      _buildBulletPoint('Secure authentication via OTP (One-Time Password)'),
                      _buildBulletPoint('Order status notifications and confirmations'),
                      _buildBulletPoint('Payment processing and digital receipts'),
                      const SizedBox(height: 24),

                      // 3. User Accounts
                      _buildSectionTitle('3. User Accounts'),
                      _buildBulletPoint('You must provide accurate and complete information when creating an account'),
                      _buildBulletPoint('You are responsible for safeguarding your account credentials'),
                      _buildBulletPoint('You are responsible for all activities under your account'),
                      _buildBulletPoint('You must notify us immediately of any unauthorized access'),
                      _buildBulletPoint('We reserve the right to suspend accounts violating these terms'),
                      const SizedBox(height: 24),

                      // 4. OTP & Authentication
                      _buildSectionTitle('4. OTP & Authentication'),
                      _buildBulletPoint('OTPs are valid for 10 minutes from generation'),
                      _buildBulletPoint('Do not share OTPs with anyone – our staff will never ask for your OTP'),
                      _buildBulletPoint('You may request up to 5 OTPs per hour per account'),
                      _buildBulletPoint('We log OTP requests for security purposes'),
                      const SizedBox(height: 24),

                      // 5. Email Communications
                      _buildSectionTitle('5. Email Communications'),
                      _buildBodyText('By using our Service, you consent to receive transactional emails including:'),
                      _buildBulletPoint('OTP codes for login and password reset'),
                      _buildBulletPoint('Order confirmations and pickup details'),
                      _buildBulletPoint('Payment receipts and invoices'),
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
                                'To stop all emails: Delete your account via Settings → Delete Account, or contact shippings@pikupngo.com',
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

                      // 6. Prohibited Activities
                      _buildSectionTitle('6. Prohibited Activities'),
                      _buildBodyText('You agree NOT to:'),
                      _buildBulletPoint('Use the Service for any illegal purpose'),
                      _buildBulletPoint('Attempt to bypass OTP or authentication mechanisms'),
                      _buildBulletPoint('Interfere with or disrupt the Service'),
                      _buildBulletPoint('Scrape, copy, or reverse-engineer any part of the Service'),
                      _buildBulletPoint('Use automated scripts to send requests'),
                      const SizedBox(height: 24),

                      // 7. Order & Payment Terms
                      _buildSectionTitle('7. Order & Payment Terms'),
                      _buildBulletPoint('Orders are confirmed only after payment processing'),
                      _buildBulletPoint('Prices are subject to change without notice'),
                      _buildBulletPoint('We reserve the right to refuse or cancel orders'),
                      _buildBulletPoint('Refunds are processed according to our refund policy'),
                      _buildBulletPoint('Payment information is encrypted and not stored by us'),
                      const SizedBox(height: 24),

                      // 8. Limitation of Liability
                      _buildSectionTitle('8. Limitation of Liability'),
                      _buildBodyText(
                        'To the maximum extent permitted by law, Pickup Application shall not be liable for any indirect, incidental, special, consequential, or punitive damages resulting from your use of or inability to use the Service.',
                      ),
                      const SizedBox(height: 24),

                      // 9. Termination
                      _buildSectionTitle('9. Termination'),
                      _buildBodyText(
                        'We may terminate or suspend your account immediately, without prior notice, for conduct that violates these Terms or is harmful to other users or us.',
                      ),
                      _buildBodyText('You may delete your account at any time through the application settings.'),
                      const SizedBox(height: 24),

                      // 10. Changes to Terms
                      _buildSectionTitle('10. Changes to Terms'),
                      _buildBodyText(
                        'We reserve the right to modify these terms at any time. We will notify users of material changes via email or in-app notification. Continued use after changes constitutes acceptance.',
                      ),
                      const SizedBox(height: 24),

                      // 11. Governing Law
                      _buildSectionTitle('11. Governing Law'),
                      _buildBodyText(
                        'These terms shall be governed by the laws of India, without regard to conflict of law provisions.',
                      ),
                      const SizedBox(height: 24),

                      // 12. Contact Information
                      _buildSectionTitle('12. Contact Information'),
                      _buildBodyText('For questions about these Terms:'),
                      _buildBulletPoint('Email: shippings@pikupngo.com'),
                      const SizedBox(height: 32),

                      // Footer note
                      const Divider(height: 1, thickness: 1),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'By using Pickup Application, you acknowledge that you have read, understood, and agree to be bound by these Terms of Service.',
                          textAlign: TextAlign.center,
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
