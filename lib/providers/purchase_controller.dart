import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart' hide ModalBottomSheetRoute;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:movie_finder/InAppPurchase/iap_products.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PurchaseController with ChangeNotifier {
  static List<String> activeTiers = [];
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;

  /// Hydrates cached entitlements synchronously from already-loaded prefs
  /// so cold-start screens know ad-free status before the first frame.
  static void hydrateFromPrefs(SharedPreferences prefs) {
    final List<String>? tiers = prefs.getStringList('subscription_tiers');
    final String? legacyTier = prefs.getString('subscription_tier');

    final loaded = <String>{};
    if (tiers != null && tiers.isNotEmpty) {
      loaded.addAll(tiers);
    } else if (legacyTier != null && legacyTier != 'none') {
      loaded.add(legacyTier);
    }
    if (loaded.isNotEmpty) {
      activeTiers = loaded.toList();
    }
  }

  static bool get isAdFree =>
      activeTiers.contains(IapProducts.adFree) ||
      activeTiers.contains(IapProducts.ultimate) ||
      activeTiers.contains(IapProducts.monthly) ||
      activeTiers.contains(IapProducts.yearly) ||
      activeTiers.contains(IapProducts.legacyLifetime);

  static bool get isPremiumUnlocked =>
      activeTiers.contains(IapProducts.premium) ||
      activeTiers.contains(IapProducts.ultimate) ||
      activeTiers.contains(IapProducts.monthly) ||
      activeTiers.contains(IapProducts.yearly) ||
      activeTiers.contains(IapProducts.legacyLifetime);

  static bool get hasFullAccess => isAdFree && isPremiumUnlocked;

  /// Yearly / lifetime / ultimate — skip paywall & hide subscription UI.
  static bool get hasYearlyPurchase =>
      activeTiers.contains(IapProducts.yearly) ||
      activeTiers.contains(IapProducts.ultimate) ||
      activeTiers.contains(IapProducts.legacyLifetime);

  PurchaseController() {
    debugPrint("PurchaseController initialized");
    final Stream<List<PurchaseDetails>> purchaseUpdated =
        _inAppPurchase.purchaseStream;
    _subscription = purchaseUpdated.listen(
      (purchaseDetailsList) {
        _listenToPurchaseUpdated(purchaseDetailsList);
      },
      onDone: () {
        _subscription.cancel();
      },
      onError: (error) {
        debugPrint("Purchase stream error: $error");
      },
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  void _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) {
    purchaseDetailsList.forEach((PurchaseDetails purchaseDetails) async {
      if (purchaseDetails.status == PurchaseStatus.purchased ||
          purchaseDetails.status == PurchaseStatus.restored) {
        log("Purchase detected/restored: ${purchaseDetails.productID}");
        await purchase(purchaseDetails.productID);
      }
      if (purchaseDetails.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchaseDetails);
      }
    });
  }

  Future<void> purchase(String tier) async {
    log("Activating tier: $tier");
    if (!activeTiers.contains(tier)) {
      activeTiers.add(tier);
      await _saveTiers();
      notifyListeners();
    }
  }

  Future<void> _saveTiers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList("subscription_tiers", activeTiers);
    // Legacy support
    if (activeTiers.isNotEmpty) {
      await prefs.setString('subscription_tier', activeTiers.last);
    }
  }

  Future<void> restorePurchases() async {
    log("Triggering restore purchases...");
    final bool available = await _inAppPurchase.isAvailable();
    if (!available) {
      log("Store not available for restoration");
      return;
    }
    await _inAppPurchase.restorePurchases();
  }

  static bool isTierPurchased(String tierId) {
    if (activeTiers.contains(IapProducts.ultimate) ||
        activeTiers.contains(IapProducts.yearly) ||
        activeTiers.contains(IapProducts.legacyLifetime)) {
      return true;
    }
    if (tierId == IapProducts.monthly) {
      return activeTiers.contains(IapProducts.monthly) ||
          activeTiers.contains(IapProducts.yearly) ||
          activeTiers.contains(IapProducts.legacyLifetime);
    }
    return activeTiers.contains(tierId);
  }
}
