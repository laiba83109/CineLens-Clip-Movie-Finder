import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:movie_finder/InAppPurchase/iap_products.dart';
import 'package:movie_finder/providers/purchase_controller.dart';
import 'package:provider/provider.dart';

/// One-shot Play Billing launches (trial / seasonal discount / plan buy).
class IapCheckout {
  static Future<void> startMonthlyFreeTrial(BuildContext context) async {
    await buy(
      context: context,
      productId: IapProducts.monthly,
      preferTrial: true,
      preferYearlyOffer: false,
    );
  }

  /// Seasonal / Claim Now — buys `yearly_subscription` with offer id `seasonaloffer`.
  static Future<void> startYearlyOffer(BuildContext context) async {
    await buy(
      context: context,
      productId: IapProducts.yearly,
      preferTrial: false,
      preferYearlyOffer: true,
    );
  }

  static Future<void> buy({
    required BuildContext context,
    required String productId,
    bool preferTrial = false,
    bool preferYearlyOffer = false,
  }) async {
    final purchaseController =
        Provider.of<PurchaseController>(context, listen: false);

    EasyLoading.show(status: 'loading_ellipsis'.tr);
    StreamSubscription<List<PurchaseDetails>>? sub;
    try {
      final iap = InAppPurchase.instance;
      if (!await iap.isAvailable()) {
        EasyLoading.dismiss();
        EasyLoading.showToast('store_not_available'.tr);
        return;
      }

      final response = await iap.queryProductDetails({productId});
      ProductDetails? product;
      if (productId == IapProducts.monthly) {
        product = IapProducts.pickMonthlyOffer(
          response.productDetails,
          preferTrial: preferTrial,
        );
      } else if (productId == IapProducts.yearly) {
        product = IapProducts.pickYearlyOffer(
          response.productDetails,
          preferOffer: preferYearlyOffer,
        );
      } else {
        for (final p in response.productDetails) {
          if (p.id == productId) {
            product = p;
            break;
          }
        }
      }

      if (product == null) {
        EasyLoading.dismiss();
        EasyLoading.showToast('store_not_available'.tr);
        return;
      }

      String? offerToken;

      if (Platform.isAndroid && product is GooglePlayProductDetails) {
        offerToken = product.offerToken;
        final offerId = IapProducts.androidOfferId(product);

        if (preferYearlyOffer &&
            (offerId?.toLowerCase() != IapProducts.yearlyOfferId ||
                offerToken == null ||
                offerToken.isEmpty)) {
          EasyLoading.dismiss();
          debugPrint(
            'Yearly seasonal offer ${IapProducts.yearlyOfferId} not found '
            '(got offerId=$offerId).',
          );
          EasyLoading.showToast('discount_offer_unavailable'.tr);
          return;
        }

        debugPrint(
          'Starting subscription purchase: product=${product.id} '
          'offerId=$offerId hasToken=${offerToken != null}',
        );
      }

      debugPrint(
        'IapCheckout buy product=$productId preferYearlyOffer=$preferYearlyOffer '
        'preferTrial=$preferTrial hasOfferToken=${offerToken != null}',
      );

      final completer = Completer<PurchaseDetails?>();
      sub = iap.purchaseStream.listen(
        (purchases) async {
          for (final purchase in purchases) {
            if (purchase.productID != productId) continue;
            if (purchase.status == PurchaseStatus.pending) continue;

            if (purchase.pendingCompletePurchase) {
              await iap.completePurchase(purchase);
            }

            if (purchase.status == PurchaseStatus.purchased ||
                purchase.status == PurchaseStatus.restored) {
              await purchaseController.purchase(purchase.productID);
              if (!completer.isCompleted) completer.complete(purchase);
            } else if (purchase.status == PurchaseStatus.error ||
                purchase.status == PurchaseStatus.canceled) {
              if (!completer.isCompleted) completer.complete(purchase);
            }
          }
        },
        onError: (e) {
          if (!completer.isCompleted) completer.completeError(e);
        },
      );

      final PurchaseParam param = Platform.isAndroid
          ? GooglePlayPurchaseParam(
              productDetails: product,
              offerToken: offerToken,
            )
          : PurchaseParam(productDetails: product);

      final launched = await iap.buyNonConsumable(purchaseParam: param);
      EasyLoading.dismiss();
      if (!launched) {
        EasyLoading.showToast('store_not_available'.tr);
        return;
      }

      final result = await completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () => null,
      );

      if (result?.status == PurchaseStatus.error) {
        EasyLoading.showToast(result?.error?.message ?? 'purchase_failed'.tr);
      }
    } catch (e) {
      debugPrint('IapCheckout failed: $e');
      EasyLoading.dismiss();
      EasyLoading.showToast('purchase_failed'.tr);
    } finally {
      await sub?.cancel();
    }
  }
}
