import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SeasonalOffer {
  final String title;
  final Color color;
  final String boxImageUrl;

  const SeasonalOffer({
    required this.title,
    required this.color,
    required this.boxImageUrl,
  });
}

class SeasonalOfferService {
  static const _url = 'http://charismaapps.co/json/SesonalOffer_Json.json';

  static Future<SeasonalOffer?> fetch() async {
    try {
      final response = await http.get(Uri.parse(_url)).timeout(
        const Duration(seconds: 8),
      );
      if (response.statusCode != 200) return null;
      return parse(response.body);
    } catch (e) {
      debugPrint('SeasonalOffer fetch failed: $e');
      return null;
    }
  }

  /// API sometimes returns a broken array-like payload:
  /// [ "Title":"...", "Color":"...", "Box":"..." ]
  static SeasonalOffer? parse(String body) {
    final trimmed = body.trim();
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map<String, dynamic>) {
        return _fromMap(decoded);
      }
      if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
        return _fromMap(Map<String, dynamic>.from(decoded.first as Map));
      }
    } catch (_) {
      // Fall through to regex parse for non-JSON payloads.
    }

    final title =
        RegExp(r'"Title"\s*:\s*"([^"]*)"').firstMatch(trimmed)?.group(1);
    final color =
        RegExp(r'"Color"\s*:\s*"([^"]*)"').firstMatch(trimmed)?.group(1);
    final box = RegExp(r'"Box"\s*:\s*"([^"]*)"').firstMatch(trimmed)?.group(1);
    if (title == null || box == null || box.isEmpty) return null;
    return SeasonalOffer(
      title: title,
      color: _parseColor(color),
      boxImageUrl: box,
    );
  }

  static SeasonalOffer? _fromMap(Map<String, dynamic> map) {
    final title = map['Title']?.toString();
    final box = map['Box']?.toString();
    if (title == null || box == null || box.isEmpty) return null;
    return SeasonalOffer(
      title: title,
      color: _parseColor(map['Color']?.toString()),
      boxImageUrl: box,
    );
  }

  static Color _parseColor(String? raw) {
    if (raw == null || raw.isEmpty) return const Color(0xffFD7501);
    var value = raw.trim();
    if (value.startsWith('0x') || value.startsWith('0X')) {
      value = value.substring(2);
    }
    if (value.startsWith('#')) value = value.substring(1);
    final intVal = int.tryParse(value, radix: 16);
    if (intVal == null) return const Color(0xffFD7501);
    if (value.length <= 6) return Color(0xFF000000 | intVal);
    return Color(intVal);
  }
}
