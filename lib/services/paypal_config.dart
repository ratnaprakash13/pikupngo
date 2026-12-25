/// PayPal Configuration for PickUP Mobile Application
///
/// MATCHES: pickup-web/src/environments/environment.prod.ts
///
/// WHEN YOU RECEIVE LIVE PAYPAL APPROVAL:
/// 1. Go to https://developer.paypal.com/dashboard/applications/live
/// 2. Copy your Live Client ID
/// 3. Replace 'sb' below with your live Client ID (e.g. 'AbC123...')
/// The app will automatically switch from Sandbox to Live Production PayPal mode!
class PayPalConfig {
  /// PayPal REST App Client ID
  /// Verified Official Live Client ID for Pikup N Go (Prabhuvaram Maddela)
  static String clientId = 'BAAVoaMIqE6PnRisKoeDXMBXOo9N9IQEg8BIFZhc5Hq3gC26IoXo8QQ9QgrmXDtZUFv8rbKoWWmDfzdA4I';

  /// Standard currency code for PickUP marketplace transactions
  static const String currency = 'USD';

  /// Whether PayPal is operating in live production mode
  static bool get isLive {
    return clientId.isNotEmpty &&
        clientId.trim() != 'sb' &&
        !clientId.toLowerCase().contains('sandbox');
  }

  /// Base PayPal checkout URL depending on live or sandbox mode
  static String get checkoutBaseUrl {
    return isLive
        ? 'https://www.paypal.com/checkoutnow'
        : 'https://www.sandbox.paypal.com/checkoutnow';
  }

  /// Base PayPal API endpoint
  static String get apiBaseUrl {
    return isLive
        ? 'https://api-m.paypal.com'
        : 'https://api-m.sandbox.paypal.com';
  }
}
