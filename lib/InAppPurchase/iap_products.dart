import 'dart:io';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

class IapProducts {
  // Legacy packs (still honored for existing buyers).
  static const adFree = 'adfree_moviefinder';
  static const premium = 'premium_feature';
  static const ultimate = 'ultimate_pack';
  static const legacyLifetime = 'lifetime_purchase';

  // Current Play subscriptions (Monthly + Yearly).
  static const monthly = 'monthly_purchase';
  static const yearly = 'yearly_subscription';
  static const freeTrialOfferId = 'freetrail';
  static const yearlyOfferId = 'seasonaloffer';

  static const Set<String> storeIds = {
    monthly,
    yearly,
    adFree,
    premium,
    ultimate,
  };

  static bool isFullAccessProduct(String id) =>
      id == monthly ||
      id == yearly ||
      id == legacyLifetime ||
      id == ultimate;

  static Future<Map<String, ProductDetails>> load() async {
    final iap = InAppPurchase.instance;
    if (!await iap.isAvailable()) return {};

    final response = await iap.queryProductDetails(storeIds);
    final map = <String, ProductDetails>{};

    for (final product in response.productDetails) {
      final existing = map[product.id];
      if (existing == null) {
        map[product.id] = product;
        continue;
      }
      if (product.id == monthly) {
        final prefer = pickMonthlyOffer(
          [existing, product],
          preferTrial: false,
        );
        if (prefer != null) map[product.id] = prefer;
      } else if (product.id == yearly) {
        final prefer = pickYearlyOffer(
          [existing, product],
          preferOffer: false,
        );
        if (prefer != null) map[product.id] = prefer;
      } else {
        map[product.id] = product;
      }
    }
    return map;
  }

  /// Picks monthly base plan or `freetrail` offer when available on Android.
  static ProductDetails? pickMonthlyOffer(
    List<ProductDetails> details, {
    required bool preferTrial,
  }) {
    return pickSubscriptionOffer(
      details,
      productId: monthly,
      offerId: freeTrialOfferId,
      preferOffer: preferTrial,
    );
  }

  /// Picks yearly base plan or `seasonaloffer` offer when available on Android.
  static ProductDetails? pickYearlyOffer(
    List<ProductDetails> details, {
    required bool preferOffer,
  }) {
    return pickSubscriptionOffer(
      details,
      productId: yearly,
      offerId: yearlyOfferId,
      preferOffer: preferOffer,
    );
  }

  /// Picks a subscription's base plan or a specific [offerId] on Android.
  static ProductDetails? pickSubscriptionOffer(
    List<ProductDetails> details, {
    required String productId,
    required String offerId,
    required bool preferOffer,
  }) {
    final matching =
        details.where((p) => p.id == productId).toList(growable: false);
    if (matching.isEmpty) return null;
    if (!Platform.isAndroid) return matching.first;

    ProductDetails? base;
    ProductDetails? specialOffer;
    final targetOffer = offerId.toLowerCase();

    for (final product in matching) {
      if (product is! GooglePlayProductDetails ||
          product.subscriptionIndex == null ||
          product.productDetails.subscriptionOfferDetails == null) {
        base ??= product;
        continue;
      }
      final offer = product.productDetails
          .subscriptionOfferDetails![product.subscriptionIndex!];
      final currentOfferId = offer.offerId?.toLowerCase();
      if (currentOfferId == null || currentOfferId.isEmpty) {
        base ??= product;
      } else if (currentOfferId == targetOffer) {
        specialOffer ??= product;
      }
    }

    if (preferOffer && specialOffer != null) return specialOffer;
    return base ?? specialOffer ?? matching.first;
  }

  static String? androidOfferId(ProductDetails product) {
    if (!Platform.isAndroid || product is! GooglePlayProductDetails) {
      return null;
    }
    final index = product.subscriptionIndex;
    final offers = product.productDetails.subscriptionOfferDetails;
    if (index == null || offers == null || index < 0 || index >= offers.length) {
      return null;
    }
    return offers[index].offerId;
  }

  static String priceFor(Map<String, ProductDetails> products, String id) {
    return displayPrice(products[id]?.price ?? '--');
  }

  /// Strikethrough compare for Yearly using Monthly × 12 when available.
  static String? yearlyComparePrice(Map<String, ProductDetails> products) {
    final monthlyProduct = products[monthly];
    if (monthlyProduct == null) return null;
    final yearlyTotal = monthlyProduct.rawPrice * 12;
    final template = products[yearly]?.price ?? monthlyProduct.price;
    return displayPrice(formatPriceLike(template, yearlyTotal));
  }

  /// Drop useless trailing decimals like `.00` (keeps thousand separators).
  static String displayPrice(String price) {
    if (price.isEmpty || price == '--') return price;
    final lastDot = price.lastIndexOf('.');
    final lastComma = price.lastIndexOf(',');
    // Decimal separator is whichever of `.` / `,` appears last when both exist,
    // otherwise only `.` is treated as decimal (e.g. "Rs 14,000.00").
    if (lastDot < 0 && lastComma < 0) return price;
    final decimalAt = (lastDot >= 0 && lastComma >= 0)
        ? (lastDot > lastComma ? lastDot : lastComma)
        : (lastDot >= 0 ? lastDot : -1);
    if (decimalAt < 0) return price; // lone commas are thousand separators
    final fraction = price.substring(decimalAt + 1);
    if (fraction.isEmpty || !RegExp(r'^0+$').hasMatch(fraction)) {
      return price;
    }
    return price.substring(0, decimalAt);
  }

  static String formatPriceLike(String referencePrice, double value) {
    final match = RegExp(r'([\d][\d,.]*)').firstMatch(referencePrice);
    if (match == null) return referencePrice;

    final refNumeric = match.group(1)!;
    final formatted = _formatValueLike(refNumeric, value);
    return referencePrice.replaceFirst(refNumeric, formatted);
  }

  static String _formatValueLike(String refNumeric, double value) {
    if (!value.isFinite) return refNumeric;
    final format = _numericFormat(refNumeric);
    final isWhole = (value - value.roundToDouble()).abs() < 0.0001;
    var str = (format.decimalPlaces == 0 || isWhole)
        ? value.round().toString()
        : value.toStringAsFixed(format.decimalPlaces);
    if (!isWhole && format.decimalSeparator != '.') {
      str = str.replaceAll('.', format.decimalSeparator);
    }
    if (format.thousandSeparator.isNotEmpty) {
      final parts = isWhole ? [str] : str.split(format.decimalSeparator);
      parts[0] = _insertThousandSep(parts[0], format.thousandSeparator);
      str = parts.join(format.decimalSeparator);
    }
    return str;
  }

  static _NumericFormat _numericFormat(String ref) {
    final lastComma = ref.lastIndexOf(',');
    final lastDot = ref.lastIndexOf('.');

    if (lastComma >= 0 && lastDot >= 0) {
      if (lastComma > lastDot) {
        return _NumericFormat(
          decimalSeparator: ',',
          thousandSeparator: '.',
          decimalPlaces: ref.length - lastComma - 1,
        );
      }
      return _NumericFormat(
        decimalSeparator: '.',
        thousandSeparator: ',',
        decimalPlaces: ref.length - lastDot - 1,
      );
    }
    if (lastComma >= 0) {
      final after = ref.substring(lastComma + 1);
      if (after.length <= 2 && ref.length <= 6) {
        return _NumericFormat(
          decimalSeparator: ',',
          decimalPlaces: after.length,
        );
      }
      return _NumericFormat(thousandSeparator: ',', decimalPlaces: 0);
    }
    if (lastDot >= 0) {
      final after = ref.substring(lastDot + 1);
      if (after.length <= 2 && ref.length <= 6) {
        return _NumericFormat(
          decimalSeparator: '.',
          decimalPlaces: after.length,
        );
      }
      return _NumericFormat(thousandSeparator: '.', decimalPlaces: 0);
    }
    return _NumericFormat(decimalPlaces: 0);
  }

  static String _insertThousandSep(String digits, String sep) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    final mod = digits.length % 3;
    if (mod > 0) {
      buffer.write(digits.substring(0, mod));
      if (digits.length > mod) buffer.write(sep);
    }
    for (var i = mod; i < digits.length; i += 3) {
      if (i > mod) buffer.write(sep);
      buffer.write(digits.substring(i, i + 3));
    }
    return buffer.toString();
  }
}

class _NumericFormat {
  const _NumericFormat({
    this.decimalSeparator = '.',
    this.thousandSeparator = '',
    this.decimalPlaces = 0,
  });

  final String decimalSeparator;
  final String thousandSeparator;
  final int decimalPlaces;
}
