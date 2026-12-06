import 'package:url_launcher/url_launcher.dart';

import '../config.dart';

/// Phone, text and web actions. All go through the OS; the app never sends
/// anything on the user's behalf without them pressing send.
class Launcher {
  static String _clean(String phone) => phone.replaceAll(RegExp(r'[^0-9+]'), '');

  static Future<bool> call(String phone) =>
      launchUrl(Uri(scheme: 'tel', path: _clean(phone)));

  static Future<bool> text(String phone, {String? body}) => launchUrl(Uri(
        scheme: 'sms',
        path: _clean(phone),
        // `queryParameters` encodes spaces as '+', which some SMS apps show
        // literally, so build the query by hand with %20.
        query: body == null ? null : 'body=${Uri.encodeComponent(body)}',
      ));

  static Future<bool> web(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  static Future<bool> callCrisisLine() => call(AppConfig.crisisCallNumber);
  static Future<bool> textCrisisLine() => text(AppConfig.crisisTextNumber);
  static Future<bool> openCrisisWebsite() => web(AppConfig.crisisWebsite);
  static Future<bool> call911() => call(AppConfig.emergencyNumber);
}
