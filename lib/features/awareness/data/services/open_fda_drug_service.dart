import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lupus_app/features/awareness/data/models/drug_info_model.dart';

/// Free official U.S. FDA Drug Label API (no API key or subscription required).
/// Endpoint: https://api.fda.gov/drug/label.json
class OpenFdaDrugService {
  OpenFdaDrugService._();

  static final OpenFdaDrugService instance = OpenFdaDrugService._();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.fda.gov',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 12),
    ),
  );

  Future<List<DrugInfoModel>> searchDrugs(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) return const [];

    // Sanitize quotes for OpenFDA query syntax
    final safe = query.replaceAll('"', '').replaceAll('+', ' ');
    Response<dynamic> response;

    try {
      response = await _dio.get<dynamic>(
        '/drug/label.json',
        queryParameters: {
          'search': 'openfda.brand_name:"$safe"+openfda.generic_name:"$safe"',
          'limit': 5,
        },
      );
    } on DioException catch (e) {
      // OpenFDA returns 404 when exact field match has 0 results -> retry broader search
      if (e.response?.statusCode == 404) {
        try {
          response = await _dio.get<dynamic>(
            '/drug/label.json',
            queryParameters: {
              'search': safe,
              'limit': 5,
            },
          );
        } on DioException catch (inner) {
          if (inner.response?.statusCode == 404) return const [];
          rethrow;
        }
      } else {
        rethrow;
      }
    }

    final data = response.data;
    if (data is! Map<String, dynamic>) return const [];
    final results = data['results'];
    if (results is! List) return const [];

    final parsed = <DrugInfoModel>[];
    for (var i = 0; i < results.length; i++) {
      final item = results[i];
      if (item is! Map<String, dynamic>) continue;
      final openfda = (item['openfda'] is Map<String, dynamic>)
          ? item['openfda'] as Map<String, dynamic>
          : const <String, dynamic>{};

      final brand = _firstString(openfda['brand_name']);
      final generic = _firstString(openfda['generic_name']);
      final displayTitle = brand ?? generic ?? query;
      final scientific = generic ?? brand ?? query;

      final indications = _cleanText(
        _firstString(item['indications_and_usage']) ??
            _firstString(item['purpose']) ??
            'See official FDA drug label for approved indications.',
        maxLen: 420,
      );

      final warningsRaw = _firstString(item['warnings_and_cautions']) ??
          _firstString(item['warnings']) ??
          _firstString(item['precautions']) ??
          'Always consult your rheumatologist before combining this medication with lupus treatments.';

      final sideEffectsRaw = _firstString(item['adverse_reactions']) ??
          _firstString(item['stop_use']) ??
          'Contact your doctor if you experience any unusual side effects.';

      final dosageRaw = _cleanText(
        _firstString(item['dosage_and_administration']) ??
            'Follow your doctor or pharmacist dosage instructions carefully.',
        maxLen: 360,
      );

      final pregnancyRaw = _cleanText(
        _firstString(item['pregnancy']) ??
            _firstString(item['pregnancy_or_breast_feeding']) ??
            'Consult your doctor before using during pregnancy or breastfeeding.',
        maxLen: 320,
      );

      parsed.add(
        DrugInfoModel(
          id: 'fda_${i}_${displayTitle.hashCode}',
          nameAr: displayTitle,
          nameEn: displayTitle,
          scientificName: scientific,
          categoryAr: 'نتيجة من U.S. FDA',
          categoryEn: 'U.S. FDA Label',
          roleAr: indications,
          roleEn: indications,
          precautionsAr: _toBulletList(warningsRaw),
          precautionsEn: _toBulletList(warningsRaw),
          sideEffectsAr: _toBulletList(sideEffectsRaw),
          sideEffectsEn: _toBulletList(sideEffectsRaw),
          howToTakeAr: dosageRaw,
          howToTakeEn: dosageRaw,
          pregnancyInfoAr: pregnancyRaw,
          pregnancyInfoEn: pregnancyRaw,
          safetyLevel: DrugSafetyLevel.supervised,
          sourceName: 'U.S. FDA (OpenFDA Official API)',
          isFromOpenFda: true,
          accentColor: const Color(0xFF0284C7),
        ),
      );
    }

    return parsed;
  }

  String? _firstString(dynamic value) {
    if (value is List && value.isNotEmpty) {
      final first = value.first;
      if (first is String && first.trim().isNotEmpty) return first.trim();
    } else if (value is String && value.trim().isNotEmpty) {
      return value.trim();
    }
    return null;
  }

  String _cleanText(String text, {int maxLen = 380}) {
    final normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.length <= maxLen) return normalized;
    return '${normalized.substring(0, maxLen).trim()}…';
  }

  List<String> _toBulletList(String raw) {
    final cleaned = _cleanText(raw, maxLen: 520);
    final sentences = cleaned
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.length > 12)
        .take(4)
        .toList();
    if (sentences.isEmpty) return [cleaned];
    return sentences;
  }
}
