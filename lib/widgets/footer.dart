import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    if (isMobile) {
      return Container(
        color: const Color(0xFFF0F7F4),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 32,
                  errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Pick Up & Go',
                  style: TextStyle(
                    color: AppColors.darkNavy,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                _MobileFooterLink(title: 'About', route: '/about'),
                _MobileFooterLink(title: 'Contact', route: '/contact'),
                _MobileFooterLink(title: 'FAQ', route: '/faq'),
                _MobileFooterLink(title: 'Privacy', route: '/privacy'),
                _MobileFooterLink(title: 'Terms', route: '/terms'),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '© ${DateTime.now().year} Pikup N Go. All rights reserved.',
              style: TextStyle(color: AppColors.darkNavy.withOpacity(0.65), fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Container(
      color: AppColors.darkNavy,
      padding: const EdgeInsets.only(top: 48, bottom: 24),
      child: ResponsiveContainer(
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Expanded(flex: 2, child: _FooterAboutSection()),
                SizedBox(width: 48),
                Expanded(child: _FooterLinksSection()),
                SizedBox(width: 32),
                Expanded(child: _FooterLegalSection()),
              ],
            ),
            const SizedBox(height: 40),
            Divider(color: Colors.white.withOpacity(0.1)),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: 10,
              spacing: 20,
              children: [
                Text(
                  '© ${DateTime.now().year} Pikup N Go. All rights reserved.',
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
                ),
                Text(
                  'Nationwide US Delivery Marketplace',
                  style: TextStyle(color: AppColors.primaryLight.withOpacity(0.8), fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterAboutSection extends StatelessWidget {
  const _FooterAboutSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          'assets/images/logo.png',
          height: 32,
          errorBuilder: (context, error, stackTrace) => const Text(
            'Pikup N Go',
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Pikup N Go helps customers connect with carriers and drivers for vehicles, household items, moves, freight, and more. Post a shipment and get competitive pricing instantly.',
          style: TextStyle(color: Colors.white.withOpacity(0.7), height: 1.6, fontSize: 14),
        ),
      ],
    );
  }
}

class _FooterLinksSection extends StatelessWidget {
  const _FooterLinksSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'QUICK LINKS',
          style: TextStyle(
            color: AppColors.primaryLight,
            fontWeight: FontWeight.bold,
            fontSize: 14,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        _FooterLink(title: 'Home', route: '/'),
        _FooterLink(title: 'Request Pickup', route: '/newshipment'),
        _FooterLink(title: 'For Drivers', route: '/drive'),
        _FooterLink(title: 'About Us', route: '/about'),
        _FooterLink(title: 'Contact', route: '/contact'),
      ],
    );
  }
}

class _FooterLegalSection extends StatelessWidget {
  const _FooterLegalSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'LEGAL & POLICIES',
          style: TextStyle(
            color: AppColors.primaryLight,
            fontWeight: FontWeight.bold,
            fontSize: 14,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        _FooterLink(title: 'Privacy Policy', route: '/privacy'),
        _FooterLink(title: 'Terms of Service', route: '/terms'),
        _FooterLink(title: 'Driver Agreement', route: '/terms'),
        _FooterLink(title: 'Support Center', route: '/contact'),
      ],
    );
  }
}

class _MobileFooterLink extends StatelessWidget {
  final String title;
  final String route;

  const _MobileFooterLink({required this.title, required this.route});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Text(
          title,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String title;
  final String route;

  const _FooterLink({required this.title, required this.route});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        child: Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
