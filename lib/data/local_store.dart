import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStore {
  LocalStore._(this._preferences);

  final SharedPreferences _preferences;

  static Future<LocalStore> create() async {
    final preferences = await SharedPreferences.getInstance();
    return LocalStore._(preferences);
  }

  static const _userKey = 'local_user';
  static const _sessionKey = 'is_logged_in';
  static const _cartKey = 'local_cart';
  static const _ordersKey = 'local_orders';
  static const _favouritesKey = 'local_favourites';
  static const _addressesKey = 'local_addresses';
  static const _onboardingKey = 'onboarding_complete';
  static const _languageKey = 'app_language';
  static const _foodModeKey = 'food_mode';
  static const _walletKey = 'wallet_balance';
  static const _recentSearchesKey = 'recent_searches';
  static const _offerAlertsKey = 'offer_alerts';

  bool get isLoggedIn => _preferences.getBool(_sessionKey) ?? false;
  bool get isOnboardingComplete => _preferences.getBool(_onboardingKey) ?? false;
  Future<void> setLoggedIn(bool value) => _preferences.setBool(_sessionKey, value);
  Future<void> setOnboardingComplete(bool value) => _preferences.setBool(_onboardingKey, value);

  String get languageCode => _preferences.getString(_languageKey) ?? 'english';
  Future<void> setLanguageCode(String value) => _preferences.setString(_languageKey, value);

  String get foodMode => _preferences.getString(_foodModeKey) ?? 'all';
  Future<void> setFoodMode(String value) => _preferences.setString(_foodModeKey, value);

  double get walletBalance => _preferences.getDouble(_walletKey) ?? 245;
  Future<void> setWalletBalance(double value) => _preferences.setDouble(_walletKey, value);

  List<String> get recentSearches => _preferences.getStringList(_recentSearchesKey) ??
      <String>['Pizza', 'Wow! Momo', 'Biryani', 'Burger Junction', 'Chinese'];
  Future<void> setRecentSearches(List<String> value) =>
      _preferences.setStringList(_recentSearchesKey, value);

  bool get offerAlerts => _preferences.getBool(_offerAlertsKey) ?? false;
  Future<void> setOfferAlerts(bool value) => _preferences.setBool(_offerAlertsKey, value);

  Map<String, dynamic>? readUser() => _readMap(_userKey);
  Future<void> writeUser(Map<String, dynamic> value) => _writeMap(_userKey, value);

  List<Map<String, dynamic>> readCart() => _readMapList(_cartKey);
  Future<void> writeCart(List<Map<String, dynamic>> value) => _writeMapList(_cartKey, value);

  List<Map<String, dynamic>> readOrders() => _readMapList(_ordersKey);
  Future<void> writeOrders(List<Map<String, dynamic>> value) => _writeMapList(_ordersKey, value);

  List<String> readFavourites() => _preferences.getStringList(_favouritesKey) ?? <String>[];
  Future<void> writeFavourites(List<String> value) => _preferences.setStringList(_favouritesKey, value);

  List<Map<String, dynamic>> readAddresses() => _readMapList(_addressesKey);
  Future<void> writeAddresses(List<Map<String, dynamic>> value) => _writeMapList(_addressesKey, value);

  Map<String, dynamic>? _readMap(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return null;
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  List<Map<String, dynamic>> _readMapList(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<void> _writeMap(String key, Map<String, dynamic> value) {
    return _preferences.setString(key, jsonEncode(value));
  }

  Future<void> _writeMapList(String key, List<Map<String, dynamic>> value) {
    return _preferences.setString(key, jsonEncode(value));
  }
}
