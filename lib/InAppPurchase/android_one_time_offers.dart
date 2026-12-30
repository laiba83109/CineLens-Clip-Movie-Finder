import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Native bridge for one-time Play offers (discounted `offerpurchase`, etc.).
class AndroidOneTimeOffers {
  static const _channel = MethodChannel('moviefinder/iap_offers');

  static Future<List<AndroidOneTimeOffer>> query(String productId) async {
    if (!Platform.isAndroid) return const [];
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>(
        'getOneTimeOffers',
        {'productId': productId},
      );
      if (raw == null) return const [];
      final offers = raw
          .whereType<Map>()
          .map((m) => AndroidOneTimeOffer.fromMap(Map<String, dynamic>.from(m)))
          .toList(growable: false);
      debugPrint(
        'AndroidOneTimeOffers.query($productId) → ${offers.length} offer(s): '
        '${offers.map((o) => '${o.offerId}:${o.formattedPrice}').join(', ')}',
      );
      return offers;
    } catch (e) {
      debugPrint('AndroidOneTimeOffers.query failed: $e');
      return const [];
    }
  }

  /// Prefer exact [offerId] (`offerpurchase`), then any % discount, then cheapest.
  static Future<AndroidOneTimeOffer?> findOffer({
    required String productId,
    required String offerId,
  }) async {
    final offers = await query(productId);
    if (offers.isEmpty) return null;

    final target = offerId.toLowerCase();
    for (final offer in offers) {
      final id = offer.offerId?.toLowerCase();
      if (id == target &&
          offer.offerToken != null &&
          offer.offerToken!.isNotEmpty) {
        return offer;
      }
    }

    // Discounted seasonal offers expose percentageDiscount.
    AndroidOneTimeOffer? discounted;
    for (final offer in offers) {
      if (offer.offerToken == null || offer.offerToken!.isEmpty) continue;
      final pct = offer.percentageDiscount ?? 0;
      if (pct <= 0) continue;
      if (discounted == null ||
          offer.priceAmountMicros < discounted.priceAmountMicros) {
        discounted = offer;
      }
    }
    if (discounted != null) return discounted;

    // Cheapest tokenized offer (discounted price is lower than base).
    AndroidOneTimeOffer? cheapest;
    for (final offer in offers) {
      if (offer.offerToken == null || offer.offerToken!.isEmpty) continue;
      if (cheapest == null ||
          offer.priceAmountMicros < cheapest.priceAmountMicros) {
        cheapest = offer;
      }
    }

    // Only treat as a "discount offer" when it is cheaper than another offer.
    if (cheapest == null) return null;
    final hasHigher = offers.any(
      (o) =>
          o.offerToken != null &&
          o.offerToken!.isNotEmpty &&
          o.priceAmountMicros > cheapest!.priceAmountMicros,
    );
    return hasHigher ? cheapest : null;
  }
}

class AndroidOneTimeOffer {
  final String productId;
  final String? offerId;
  final String? offerToken;
  final String? purchaseOptionId;
  final String formattedPrice;
  final int priceAmountMicros;
  final String priceCurrencyCode;
  final int? fullPriceMicros;
  final int? percentageDiscount;

  const AndroidOneTimeOffer({
    required this.productId,
    required this.offerId,
    required this.offerToken,
    required this.purchaseOptionId,
    required this.formattedPrice,
    required this.priceAmountMicros,
    required this.priceCurrencyCode,
    required this.fullPriceMicros,
    required this.percentageDiscount,
  });

  factory AndroidOneTimeOffer.fromMap(Map<String, dynamic> map) {
    return AndroidOneTimeOffer(
      productId: map['productId']?.toString() ?? '',
      offerId: map['offerId']?.toString(),
      offerToken: map['offerToken']?.toString(),
      purchaseOptionId: map['purchaseOptionId']?.toString(),
      formattedPrice: map['formattedPrice']?.toString() ?? '',
      priceAmountMicros: (map['priceAmountMicros'] as num?)?.toInt() ?? 0,
      priceCurrencyCode: map['priceCurrencyCode']?.toString() ?? '',
      fullPriceMicros: (map['fullPriceMicros'] as num?)?.toInt(),
      percentageDiscount: (map['percentageDiscount'] as num?)?.toInt(),
    );
  }
}
