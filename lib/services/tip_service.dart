import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../config.dart';

/// "Buy us a coffee" tips through App Store / Google Play in-app purchases.
/// Tips are consumables and unlock nothing: every feature is free.
class TipService extends ChangeNotifier {
  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  bool available = false;
  bool loading = true;
  bool purchasing = false;
  String? message;
  List<ProductDetails> products = [];
  String? storeCountry;

  Future<void> init() async {
    _sub ??= _iap.purchaseStream.listen(_onPurchases, onError: (Object e) {
      purchasing = false;
      message = 'The store had a problem. Please try again later.';
      notifyListeners();
    });

    available = await _iap.isAvailable();
    if (available) {
      final resp = await _iap.queryProductDetails(AppConfig.coffeeProductIds);
      products = List.of(resp.productDetails)..sort((a, b) => a.rawPrice.compareTo(b.rawPrice));
      try {
        storeCountry = await _iap.countryCode();
      } catch (_) {
        storeCountry = null;
      }
    }
    loading = false;
    notifyListeners();
  }

  /// External PayPal / Cash App links are shown only on the US storefront.
  bool get showExternalLinks =>
      storeCountry != null &&
      AppConfig.externalTipCountries.contains(storeCountry!.toUpperCase()) &&
      (AppConfig.paypalBusinessUrl.isNotEmpty || AppConfig.cashAppBusinessUrl.isNotEmpty);

  String labelFor(ProductDetails p) {
    switch (p.id) {
      case 'coffee_small':
        return 'Coffee';
      case 'coffee_large':
        return 'Large coffee';
      case 'coffee_crew':
        return 'Coffee for the crew';
      default:
        return p.title;
    }
  }

  Future<void> buy(ProductDetails p) async {
    purchasing = true;
    message = null;
    notifyListeners();
    final param = PurchaseParam(productDetails: p);
    try {
      await _iap.buyConsumable(purchaseParam: param);
    } catch (_) {
      purchasing = false;
      message = 'Could not start the purchase.';
      notifyListeners();
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final pd in list) {
      switch (pd.status) {
        case PurchaseStatus.pending:
          purchasing = true;
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          purchasing = false;
          message = 'Thank you. Your support keeps Rally Point free for every veteran.';
          break;
        case PurchaseStatus.error:
          purchasing = false;
          message = 'The purchase did not go through.';
          break;
        case PurchaseStatus.canceled:
          purchasing = false;
          break;
      }
      if (pd.pendingCompletePurchase) {
        await _iap.completePurchase(pd);
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
