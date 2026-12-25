import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(currentRoute: '/about'),
      endDrawer: const MobileDrawer(currentRoute: '/about'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            _HeroSection(),
            _HighlightsSection(),
            _StoryAndGrowthSection(),
            _ContactAndTrustSection(),
            Footer(),
          ],
        ),
      ),
    );
  }
}

// 1. HERO SECTION
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: ResponsiveContainer(
        child: Responsive(
          mobile: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              _HeroCopy(),
              SizedBox(height: 32),
              _HeroCardVisual(),
            ],
          ),
          desktop: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: const [
              Expanded(flex: 7, child: _HeroCopy()),
              SizedBox(width: 48),
              Expanded(flex: 5, child: _HeroCardVisual()),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'ABOUT PIKUP N GO',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Delivery connections built for customers, carriers, and growing transport businesses',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Pikup N Go is a Phoenix, Arizona based web application that connects customers with carriers and drivers to help move goods with competitive pricing, clear communication, and a fully online experience.',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.secondaryText,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/newshipment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              ),
              child: const Text('Request a Shipment'),
            ),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/drive'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
              ),
              child: const Text('Offer Delivery Services'),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroCardVisual extends StatelessWidget {
  const _HeroCardVisual();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.backgroundLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.secondaryText.withOpacity(0.1)),
                ),
                child: const Text(
                  'Phoenix, Arizona',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.darkText),
                ),
              ),
              const Row(
                children: [
                  CircleAvatar(radius: 4, backgroundColor: AppColors.primary),
                  SizedBox(width: 6),
                  Text(
                    'Online Platform',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        'Customer',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Posts delivery needs online',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Icon(Icons.swap_horiz, color: AppColors.primary, size: 28),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        'Carrier / Driver',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.darkText),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Responds with service & pricing',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Designed to support transport companies, owner-operated businesses, and customers looking for value.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
              height: 1.5,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

// 2. HIGHLIGHTS SECTION
class _HighlightsSection extends StatelessWidget {
  const _HighlightsSection();

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    final List<Map<String, dynamic>> highlights = [
      {
        'icon': Icons.location_on,
        'title': 'Phoenix Based',
        'text': 'Pikup N Go is built in Phoenix, Arizona, with a local foundation and a nationwide delivery vision.',
      },
      {
        'icon': Icons.attach_money,
        'title': 'Best Price Matching',
        'text': 'Customers can connect with carriers and drivers to compare pricing and choose the delivery option that fits best.',
      },
      {
        'icon': Icons.local_shipping,
        'title': 'Business Friendly',
        'text': 'Independent drivers, self-owned vehicles registered as businesses, and transport companies can sign up and offer services.',
      },
      {
        'icon': Icons.notifications_active,
        'title': 'Online and Transactional',
        'text': 'The experience is fully online with transactional notifications and emails designed to support deliveries without spam.',
      },
    ];

    return Container(
      color: Colors.white.withOpacity(0.4),
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: ResponsiveContainer(
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: highlights.map((h) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: _HighlightCard(
                      icon: h['icon'] as IconData,
                      title: h['title'] as String,
                      text: h['text'] as String,
                    ),
                  ),
                )).toList(),
              )
            : Column(
                children: highlights.map((h) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _HighlightCard(
                    icon: h['icon'] as IconData,
                    title: h['title'] as String,
                    text: h['text'] as String,
                  ),
                )).toList(),
              ),
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _HighlightCard({
    required this.icon,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.darkText),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(color: AppColors.secondaryText, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }
}

// 3. STORY AND GROWTH SECTION
class _StoryAndGrowthSection extends StatelessWidget {
  const _StoryAndGrowthSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: ResponsiveContainer(
        child: Responsive(
          mobile: Column(
            children: const [
              _StoryCard(),
              SizedBox(height: 24),
              _GrowthCard(),
            ],
          ),
          desktop: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Expanded(flex: 7, child: _StoryCard()),
              SizedBox(width: 24),
              Expanded(flex: 5, child: _GrowthCard()),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'WHAT WE DO',
            style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          SizedBox(height: 8),
          Text(
            'A practical platform for delivery pricing and transport connections',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText, height: 1.3),
          ),
          SizedBox(height: 16),
          Text(
            'Pikup N Go helps customers get their goods or products delivered by connecting them with carriers and drivers who can offer service at a competitive price. The goal is to make shipment booking easier, faster, and more transparent.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 14, height: 1.6),
          ),
          SizedBox(height: 12),
          Text(
            'Companies and self-owned vehicles registered as businesses can sign up, list their services, and use the platform to connect with customers who need transportation support.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 14, height: 1.6),
          ),
          SizedBox(height: 12),
          Text(
            'From the first shipment request to follow-up transactional notifications and emails, the experience is intended to stay organized, useful, and free from spam-heavy communication.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 14, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _GrowthCard extends StatelessWidget {
  const _GrowthCard();

  @override
  Widget build(BuildContext context) {
    final List<String> plans = [
      'Smarter shipment matching between customers and available carriers',
      'Pooling features to improve pricing and route efficiency',
      'More integrated tools inside the app for smoother shipment management',
    ];

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkNavy.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GROWING FORWARD',
            style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 8),
          const Text(
            'What we are building next',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText),
          ),
          const SizedBox(height: 16),
          const Text(
            'We are continuing to grow Pikup N Go with features that can improve shipment flexibility, pricing, and coordination for both customers and service providers.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 20),
          Column(
            children: plans.map((plan) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.primary, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        plan,
                        style: const TextStyle(fontSize: 13, color: AppColors.darkText, height: 1.4),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// 4. CONTACT AND TRUST SECTION
class _ContactAndTrustSection extends StatelessWidget {
  const _ContactAndTrustSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 60),
      child: ResponsiveContainer(
        child: Container(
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
          clipBehavior: Clip.antiAlias,
          child: Responsive(
            mobile: Column(
              children: const [
                _ContactPanel(),
                _TrustPanel(),
              ],
            ),
            desktop: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                Expanded(flex: 7, child: _ContactPanel()),
                Expanded(flex: 5, child: _TrustPanel()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactPanel extends StatelessWidget {
  const _ContactPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: const BoxDecoration(
        gradient: AppColors.carrierGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BUSINESS INFORMATION',
            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 8),
          const Text(
            'Contact Pikup N Go',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            'If you are reviewing our business presence, onboarding as a service provider, or reaching out about shipments, you can use the details below.',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 28),
          const _ContactItem(
            icon: Icons.location_on,
            label: 'Address',
            value: '4030 N, 27th Ave, Suite J, Phoenix, AZ, USA',
          ),
          const SizedBox(height: 16),
          const _ContactItem(
            icon: Icons.email,
            label: 'Email',
            value: 'shippings@pikupngo.com',
          ),
        ],
      ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ContactItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryLight, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrustPanel extends StatelessWidget {
  const _TrustPanel();

  @override
  Widget build(BuildContext context) {
    final List<String> trustPoints = [
      'Transaction-focused communication',
      'Open to businesses and owner-operated service providers',
      'Built to grow with more delivery features and integrations',
    ];

    return Container(
      color: AppColors.backgroundLight.withOpacity(0.6),
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WHY CUSTOMERS USE US',
            style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
          ),
          const SizedBox(height: 8),
          const Text(
            'Simple, connected, and pricing focused',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.darkText, height: 1.3),
          ),
          const SizedBox(height: 16),
          const Text(
            'Customers can request service online, compare driver and carrier options, and move forward with a delivery experience that is designed to be straightforward and responsive.',
            style: TextStyle(color: AppColors.secondaryText, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 24),
          Column(
            children: trustPoints.map((tp) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield_outlined, color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tp,
                      style: const TextStyle(fontSize: 13, color: AppColors.darkText, height: 1.4, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
}
