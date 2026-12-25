import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/about_screen.dart';
import 'screens/new_shipment_screen.dart';
import 'screens/price_confirmation_screen.dart';
import 'screens/drive_carrier_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/contact_screen.dart';
import 'screens/privacy_screen.dart';
import 'screens/terms_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/shipment_detail_screen.dart';
import 'screens/driver_profile_screen.dart';
import 'services/auth_service.dart';
import 'utils/http_overrides.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupHttpOverrides();
  await AuthService.loadSession();
  runApp(const PickupApp());
}

class PickupApp extends StatelessWidget {
  const PickupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pikup N Go - Nationwide US Delivery Marketplace',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/home': (context) => const HomeScreen(),
        '/about': (context) => const AboutScreen(),
        '/newshipment': (context) => const NewShipmentScreen(),
        '/price-and-confirmation': (context) => const PriceConfirmationScreen(),
        '/drive': (context) => const DriveCarrierScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/reset-password': (context) => const ResetPasswordScreen(),
        '/history': (context) => const HistoryScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/shipment-detail': (context) => const ShipmentDetailScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/contact': (context) => const ContactScreen(),
        '/privacy': (context) => const PrivacyScreen(),
        '/terms': (context) => const TermsScreen(),
        '/track': (context) => const HistoryScreen(),
        '/faq': (context) => const AboutScreen(),
        '/driver-profile': (context) => const DriverProfileScreen(),
        '/become-a-driver': (context) => const DriverProfileScreen(),
      },
    );
  }
}

