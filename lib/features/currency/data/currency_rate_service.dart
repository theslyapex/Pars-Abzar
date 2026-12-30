import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyRates {
  const CurrencyRates({required this.rates, required this.lastUpdated, required this.isStale});
  final Map<String, double> rates;
  final DateTime lastUpdated;
  final bool isStale;
}

class CurrencyRateService {
  CurrencyRateService({HttpClient? client, SharedPreferences? preferences})
      : _client = client ?? (HttpClient()
          ..connectionTimeout = const Duration(seconds: 8)
          ..idleTimeout = const Duration(seconds: 8)),
        _preferences = preferences;

  static const _cacheKey = 'pars_abzar_currency_rates_v1';
  static const _url = 'https://open.er-api.com/v6/latest/USD';
  static const _cacheDuration = Duration(hours: 24);
  final HttpClient _client;
  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async =>
      _preferences ??= await SharedPreferences.getInstance();

  Future<CurrencyRates?> loadCached() async {
    final raw = (await _prefs).getString(_cacheKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final timestamp = DateTime.parse(decoded['updatedAt'] as String);
      final rawRates = decoded['rates'] as Map<String, dynamic>;
      final rates = <String, double>{};
      for (final entry in rawRates.entries) {
        final value = (entry.value as num).toDouble();
        if (value.isFinite && value > 0) rates[entry.key] = value;
      }
      if (rates['USD'] != 1) return null;
      return CurrencyRates(
        rates: Map.unmodifiable(rates),
        lastUpdated: timestamp,
        isStale: DateTime.now().difference(timestamp) >= _cacheDuration,
      );
    } on Object {
      return null;
    }
  }

  Future<CurrencyRates> fetchLatest() async {
    final request = await _client.getUrl(Uri.parse(_url))
        .timeout(const Duration(seconds: 10));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close().timeout(const Duration(seconds: 10));
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException('پاسخ سرویس نرخ ارز ناموفق بود.');
    }
    final body = await response.transform(utf8.decoder).join()
        .timeout(const Duration(seconds: 10));
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    if (decoded['result'] != 'success' || decoded['base_code'] != 'USD') {
      throw const FormatException('پاسخ سرویس نرخ ارز معتبر نیست.');
    }
    final rawRates = decoded['rates'] as Map<String, dynamic>;
    final rates = <String, double>{};
    for (final entry in rawRates.entries) {
      if (entry.value is num) {
        final value = (entry.value as num).toDouble();
        if (value.isFinite && value > 0) rates[entry.key] = value;
      }
    }
    if (rates['USD'] != 1) throw const FormatException('نرخ پایه دلار موجود نیست.');
    final updatedAt = DateTime.fromMillisecondsSinceEpoch(
      (decoded['time_last_update_unix'] as num).toInt() * 1000,
      isUtc: true,
    );
    await (await _prefs).setString(_cacheKey, jsonEncode({
      'updatedAt': updatedAt.toIso8601String(),
      'rates': rates,
    }));
    return CurrencyRates(
      rates: Map.unmodifiable(rates),
      lastUpdated: updatedAt,
      isStale: DateTime.now().difference(updatedAt) >= _cacheDuration,
    );
  }

  Future<CurrencyRates> getRates({bool forceRefresh = false}) async {
    final cached = await loadCached();
    if (!forceRefresh && cached != null && !cached.isStale) return cached;
    if (forceRefresh && cached != null &&
        DateTime.now().difference(cached.lastUpdated) < const Duration(hours: 1)) {
      return cached;
    }
    try {
      return await fetchLatest();
    } on Object {
      if (cached != null) {
        return CurrencyRates(
          rates: cached.rates,
          lastUpdated: cached.lastUpdated,
          isStale: true,
        );
      }
      rethrow;
    }
  }

  void dispose() => _client.close(force: true);
}
