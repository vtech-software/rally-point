/// App-wide configuration. Edit this file to fill in business details.
class AppConfig {
  static const appName = 'Rally Point';
  static const companyName = 'V-tech Software LLC';
  static const copyright = '© 2026 V-tech Software LLC. Licensed under the MIT License.';
  static const version = '0.1.0';

  // ---- Veterans Crisis Line (verify against veteranscrisisline.net each release) ----
  static const crisisCallNumber = '988'; // then press 1
  static const crisisTextNumber = '838255';
  static const crisisWebsite = 'https://www.veteranscrisisline.net/';
  static const emergencyNumber = '911';

  // ---- Support / tips ----
  // In-app purchase product IDs. Create matching consumable products in
  // App Store Connect and Google Play Console.
  static const coffeeProductIds = <String>{
    'coffee_small',
    'coffee_large',
    'coffee_crew',
  };

  // External tip links (US storefront only). Leave empty to hide the buttons.
  // Use LLC business accounts, e.g. 'https://www.paypal.com/donate/?hosted_button_id=XXXX'
  // and 'https://cash.app/\$YourBusinessTag'.
  static const paypalBusinessUrl = '';
  static const cashAppBusinessUrl = '';

  // Store country codes where external links are shown.
  static const externalTipCountries = <String>{'US', 'USA'};
}
