import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:movie_finder/models/custom_ad_model.dart';

class CustomAdService {
  static const String bannerUrl =
      "https://appexsoft.appsgrid.co/json/MovieFinder-Banner.json";
  static const String interstitialUrl =
      "https://appexsoft.appsgrid.co/json/MovieFinder-Intads.json";

  static List<CustomAdModel> _banners = [];
  static List<CustomAdModel> _interstitials = [];

  static Future<void> fetchAds() async {
    try {
      final bannerRes = await http
          .get(Uri.parse(bannerUrl))
          .timeout(const Duration(seconds: 8));
      if (bannerRes.statusCode == 200) {
        final List data = jsonDecode(bannerRes.body);
        _banners = data.map((e) => CustomAdModel.fromJson(e)).toList();
        debugPrint("✅ Custom Banners Loaded: ${_banners.length}");
      }

      final intRes = await http
          .get(Uri.parse(interstitialUrl))
          .timeout(const Duration(seconds: 8));
      if (intRes.statusCode == 200) {
        final List data = jsonDecode(intRes.body);
        _interstitials = data.map((e) => CustomAdModel.fromJson(e)).toList();
        debugPrint("✅ Custom Interstitials Loaded: ${_interstitials.length}");
      }
    } catch (e) {
      debugPrint("❌ Error fetching custom ads: $e");
    }
  }

  static CustomAdModel? getRandomBanner() {
    if (_banners.isEmpty) return null;
    return _banners[Random().nextInt(_banners.length)];
  }

  static CustomAdModel? getRandomInterstitial() {
    if (_interstitials.isEmpty) return null;
    return _interstitials[Random().nextInt(_interstitials.length)];
  }
}
