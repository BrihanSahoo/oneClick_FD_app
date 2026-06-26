import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/app_images.dart';
import '../data/demo_data.dart';
import '../data/local_store.dart';
import '../models/address.dart';
import '../models/app_preferences.dart';
import '../models/cart_item.dart';
import '../models/food_addon.dart';
import '../models/food_item.dart';
import '../models/food_order.dart';
import '../models/offer.dart';
import '../models/restaurant.dart';
import '../models/user_profile.dart';

class AppController extends ChangeNotifier {
  AppController(this._store);

  final LocalStore _store;

  UserProfile? _user;
  final List<CartItem> _cart = <CartItem>[];
  final List<FoodOrder> _orders = <FoodOrder>[];
  final Set<String> _favouriteFoodIds = <String>{};
  final List<DeliveryAddress> _addresses = <DeliveryAddress>[];
  final List<String> _recentSearches = <String>[];

  String? _appliedOfferCode;
  int _shellIndex = 0;
  AppLanguage _language = AppLanguage.english;
  FoodMode _foodMode = FoodMode.nonVeg;
  bool _navBarVisible = true;
  bool _offerAlerts = false;
  double _walletBalance = 245;

  UserProfile? get user => _user;
  bool get isLoggedIn => _store.isLoggedIn && _user != null;
  bool get isOnboardingComplete => _store.isOnboardingComplete;
  List<CartItem> get cart => List.unmodifiable(_cart);
  List<FoodOrder> get orders => List.unmodifiable(_orders.reversed);
  List<DeliveryAddress> get addresses => List.unmodifiable(_addresses);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);
  int get cartCount => _cart.fold<int>(0, (sum, item) => sum + item.quantity);
  int get shellIndex => _shellIndex;
  String? get appliedOfferCode => _appliedOfferCode;
  AppLanguage get language => _language;
  FoodMode get foodMode => _foodMode;
  bool get navBarVisible => _navBarVisible;
  bool get offerAlerts => _offerAlerts;
  double get walletBalance => _walletBalance;
  bool get isVegMode => _foodMode == FoodMode.veg;
  bool get isNonVegMode => _foodMode == FoodMode.nonVeg;

  Color get accentColor => isVegMode ? const Color(0xFF169B52) : const Color(0xFFF0442F);
  Color get accentDark => isVegMode ? const Color(0xFF0E7D40) : const Color(0xFFD92F20);
  Color get accentSoft => isVegMode ? const Color(0xFFEAF8F0) : const Color(0xFFFFEFEB);

  List<FoodItem> get foods {
    switch (_foodMode) {
      case FoodMode.veg:
        return DemoData.foods.where((food) => food.isVeg).toList(growable: false);
      case FoodMode.nonVeg:
        return DemoData.foods.where((food) => !food.isVeg).toList(growable: false);
      case FoodMode.all:
        return DemoData.foods;
    }
  }

  List<Restaurant> get restaurants {
    final visibleIds = foods.map((food) => food.restaurantId).toSet();
    return DemoData.restaurants
        .where((restaurant) => visibleIds.contains(restaurant.id))
        .toList(growable: false);
  }

  List<AppOffer> get offers => DemoData.offers;

  List<FoodItem> restaurantFoods(String restaurantId, {FoodMode? mode}) {
    final selectedMode = mode ?? _foodMode;
    return DemoData.foods.where((food) {
      if (food.restaurantId != restaurantId) return false;
      if (selectedMode == FoodMode.veg) return food.isVeg;
      if (selectedMode == FoodMode.nonVeg) return !food.isVeg;
      return true;
    }).toList(growable: false);
  }

  double get subtotal => _cart.fold<double>(0, (sum, item) => sum + item.total);
  double get deliveryFee => _cart.isEmpty ? 0 : 30;
  double get tax => subtotal * 0.05;

  double get discount {
    if (_appliedOfferCode == null) return 0;
    final matches = offers.where((offer) => offer.code == _appliedOfferCode);
    if (matches.isEmpty) return 0;
    final offer = matches.first;
    if (subtotal < offer.minimumOrder) return 0;
    return offer.discountAmount.clamp(0, subtotal).toDouble();
  }

  double get grandTotal =>
      (subtotal + deliveryFee + tax - discount).clamp(0, double.infinity).toDouble();

  DeliveryAddress? get defaultAddress {
    if (_addresses.isEmpty) return null;
    return _addresses.firstWhere(
      (address) => address.isDefault,
      orElse: () => _addresses.first,
    );
  }

  Future<void> initialize() async {
    _language = AppLanguage.values.firstWhere(
      (item) => item.name == _store.languageCode,
      orElse: () => AppLanguage.english,
    );
    _foodMode = FoodMode.values.firstWhere(
      (item) => item.name == _store.foodMode,
      orElse: () => FoodMode.nonVeg,
    );
    // The global home preference is intentionally two-state. Older builds may
    // have stored `all`; normalise it to non-veg so the toggle and filtering
    // always describe the same visible state.
    if (_foodMode == FoodMode.all) {
      _foodMode = FoodMode.nonVeg;
      await _store.setFoodMode(_foodMode.name);
    }
    _walletBalance = _store.walletBalance;
    _offerAlerts = _store.offerAlerts;
    _recentSearches.addAll(_store.recentSearches);

    final userJson = _store.readUser();
    if (userJson != null) _user = UserProfile.fromJson(userJson);

    _favouriteFoodIds.addAll(_store.readFavourites());

    for (final json in _store.readAddresses()) {
      _addresses.add(DeliveryAddress.fromJson(json));
    }

    for (final json in _store.readCart()) {
      final foodId = json['foodId'] as String?;
      final quantity = json['quantity'] as int? ?? 1;
      if (foodId == null) continue;
      final matches = DemoData.foods.where((food) => food.id == foodId);
      if (matches.isEmpty) continue;
      final addonIds = (json['addonIds'] as List<dynamic>? ?? <dynamic>[])
          .map((item) => item.toString())
          .toSet();
      final addons = matches.first.addons
          .where((item) => addonIds.contains(item.id))
          .toList();
      _cart.add(
        CartItem(
          food: matches.first,
          quantity: quantity,
          addons: addons,
          note: json['note'] as String? ?? '',
        ),
      );
    }

    final storedOrders = _store.readOrders();
    for (final json in storedOrders) {
      final items = <CartItem>[];
      for (final rawItem in (json['items'] as List<dynamic>? ?? <dynamic>[])) {
        final itemJson = Map<String, dynamic>.from(rawItem as Map);
        final foodId = itemJson['foodId'] as String?;
        if (foodId == null) continue;
        final food = DemoData.foods.where((entry) => entry.id == foodId);
        if (food.isEmpty) continue;
        final addonIds = (itemJson['addonIds'] as List<dynamic>? ?? <dynamic>[])
            .map((item) => item.toString())
            .toSet();
        final addons = food.first.addons
            .where((item) => addonIds.contains(item.id))
            .toList();
        items.add(
          CartItem(
            food: food.first,
            quantity: itemJson['quantity'] as int? ?? 1,
            addons: addons,
            note: itemJson['note'] as String? ?? '',
          ),
        );
      }
      _orders.add(
        FoodOrder(
          id: json['id'] as String? ?? '',
          items: items,
          restaurantName: json['restaurantName'] as String? ?? 'Restaurant',
          address: json['address'] as String? ?? '',
          subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
          deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
          tax: (json['tax'] as num?)?.toDouble() ?? 0,
          discount: (json['discount'] as num?)?.toDouble() ?? 0,
          total: (json['total'] as num?)?.toDouble() ?? 0,
          paymentMethod: json['paymentMethod'] as String? ?? 'Cash on delivery',
          status: json['status'] as String? ?? 'Placed',
          createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
              DateTime.now(),
        ),
      );
    }

    if (_orders.isEmpty) {
      _seedDemoOrders();
      await _persistOrders();
    }

    notifyListeners();
  }

  void _seedDemoOrders() {
    final now = DateTime.now();
    _orders.addAll(<FoodOrder>[
      FoodOrder(
        id: 'ORD123456',
        items: <CartItem>[
          CartItem(food: DemoData.foodById('f5'), quantity: 1),
          CartItem(food: DemoData.foodById('f7'), quantity: 1),
        ],
        restaurantName: 'Oven Story Pizza',
        address: 'BD Block, Sector 1, Kolkata',
        subtotal: 518,
        deliveryFee: 30,
        tax: 26,
        discount: 120,
        total: 454,
        paymentMethod: 'Wallet',
        status: 'Preparing',
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      FoodOrder(
        id: 'ORD123455',
        items: <CartItem>[
          CartItem(food: DemoData.foodById('f9'), quantity: 1),
          CartItem(food: DemoData.foodById('f11'), quantity: 1),
        ],
        restaurantName: 'Behrouz Biryani',
        address: 'BD Block, Sector 1, Kolkata',
        subtotal: 618,
        deliveryFee: 20,
        tax: 31,
        discount: 75,
        total: 594,
        paymentMethod: 'UPI',
        status: 'On the way',
        createdAt: now.subtract(const Duration(minutes: 28)),
      ),
      FoodOrder(
        id: 'ORD123454',
        items: <CartItem>[CartItem(food: DemoData.foodById('f1'), quantity: 1)],
        restaurantName: 'Wow! Momo',
        address: 'BD Block, Sector 1, Kolkata',
        subtotal: 179,
        deliveryFee: 25,
        tax: 9,
        discount: 0,
        total: 213,
        paymentMethod: 'Cash on delivery',
        status: 'Delivered',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      FoodOrder(
        id: 'ORD123453',
        items: <CartItem>[CartItem(food: DemoData.foodById('f17'), quantity: 1)],
        restaurantName: 'Sushi House',
        address: 'BD Block, Sector 1, Kolkata',
        subtotal: 749,
        deliveryFee: 40,
        tax: 37,
        discount: 100,
        total: 726,
        paymentMethod: 'Wallet',
        status: 'Delivered',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      FoodOrder(
        id: 'ORD123452',
        items: <CartItem>[CartItem(food: DemoData.foodById('f3'), quantity: 1)],
        restaurantName: 'Wow! Momo',
        address: 'BD Block, Sector 1, Kolkata',
        subtotal: 199,
        deliveryFee: 25,
        tax: 10,
        discount: 0,
        total: 234,
        paymentMethod: 'UPI',
        status: 'Cancelled',
        createdAt: now.subtract(const Duration(days: 8)),
      ),
    ]);
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (name.trim().length < 2) return 'Enter your full name.';
    if (!email.contains('@')) return 'Enter a valid email address.';
    if (phone.trim().length < 10) return 'Enter a valid phone number.';
    if (password.length < 6) return 'Password must contain at least 6 characters.';

    _user = UserProfile(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      password: password,
      avatarUrl: AppImages.profileCartoon,
    );
    if (_addresses.isEmpty) {
      _addresses.add(
        const DeliveryAddress(
          id: 'home-address',
          label: 'Home',
          addressLine: 'BD Block, Sector 1',
          city: 'Kolkata',
          pincode: '700064',
          isDefault: true,
        ),
      );
    }
    await _store.writeUser(_user!.toJson());
    await _persistAddresses();
    await _store.setLoggedIn(true);
    notifyListeners();
    return null;
  }

  Future<String?> login({required String email, required String password}) async {
    final stored = _store.readUser();
    if (stored == null) return 'No local account found. Please create an account.';
    final profile = UserProfile.fromJson(stored);
    if (profile.email.toLowerCase() != email.trim().toLowerCase() ||
        profile.password != password) {
      return 'Email or password is incorrect.';
    }
    _user = profile;
    await _store.setLoggedIn(true);
    notifyListeners();
    return null;
  }

  Future<void> completeOnboarding() async {
    await _store.setOnboardingComplete(true);
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.setLoggedIn(false);
    _shellIndex = 0;
    notifyListeners();
  }

  Future<void> updateProfile({required String name, required String phone}) async {
    if (_user == null) return;
    _user = _user!.copyWith(name: name.trim(), phone: phone.trim());
    await _store.writeUser(_user!.toJson());
    notifyListeners();
  }

  void setShellIndex(int value) {
    _shellIndex = value.clamp(0, 4).toInt();
    _navBarVisible = true;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage value) async {
    if (_language == value) return;
    _language = value;
    await _store.setLanguageCode(value.name);
    notifyListeners();
  }

  Future<void> setFoodMode(FoodMode value) async {
    if (_foodMode == value) return;
    _foodMode = value;
    await _store.setFoodMode(value.name);
    notifyListeners();
  }

  void setNavBarVisible(bool value) {
    if (_navBarVisible == value) return;
    _navBarVisible = value;
    notifyListeners();
  }

  Future<void> addRecentSearch(String value) async {
    final normalized = value.trim();
    if (normalized.isEmpty) return;
    _recentSearches.removeWhere(
      (item) => item.toLowerCase() == normalized.toLowerCase(),
    );
    _recentSearches.insert(0, normalized);
    if (_recentSearches.length > 8) _recentSearches.removeLast();
    await _store.setRecentSearches(_recentSearches);
    notifyListeners();
  }

  Future<void> removeRecentSearch(String value) async {
    _recentSearches.remove(value);
    await _store.setRecentSearches(_recentSearches);
    notifyListeners();
  }

  Future<void> clearRecentSearches() async {
    _recentSearches.clear();
    await _store.setRecentSearches(_recentSearches);
    notifyListeners();
  }

  Future<void> addWalletMoney(double amount) async {
    if (amount <= 0) return;
    _walletBalance += amount;
    await _store.setWalletBalance(_walletBalance);
    notifyListeners();
  }

  Future<void> setOfferAlerts(bool value) async {
    _offerAlerts = value;
    await _store.setOfferAlerts(value);
    notifyListeners();
  }

  String tr(String key) {
    const translations = <String, Map<AppLanguage, String>>{
      'search': {
        AppLanguage.english: 'Search for restaurant, cuisine or a dish...',
        AppLanguage.hindi: 'रेस्तरां, व्यंजन या डिश खोजें...',
        AppLanguage.punjabi: 'ਰੈਸਟੋਰੈਂਟ, ਪਕਵਾਨ ਜਾਂ ਡਿਸ਼ ਖੋਜੋ...',
        AppLanguage.bengali: 'রেস্তোরাঁ, রান্না বা খাবার খুঁজুন...',
        AppLanguage.telugu: 'రెస్టారెంట్, వంటకం లేదా డిష్ వెతకండి...',
        AppLanguage.tamil: 'உணவகம், சமையல் அல்லது உணவைத் தேடுங்கள்...',
      },
      'mind': {
        AppLanguage.english: "What's on your mind? 🤔",
        AppLanguage.hindi: 'आज क्या खाने का मन है? 🤔',
        AppLanguage.punjabi: 'ਅੱਜ ਕੀ ਖਾਣ ਦਾ ਮਨ ਹੈ? 🤔',
        AppLanguage.bengali: 'আজ কী খেতে ইচ্ছে করছে? 🤔',
        AppLanguage.telugu: 'ఈరోజు ఏమి తినాలనుకుంటున్నారు? 🤔',
        AppLanguage.tamil: 'இன்று என்ன சாப்பிட ஆசை? 🤔',
      },
      'popular': {
        AppLanguage.english: 'Popular Near You',
        AppLanguage.hindi: 'आपके पास लोकप्रिय',
        AppLanguage.punjabi: 'ਤੁਹਾਡੇ ਨੇੜੇ ਪ੍ਰਸਿੱਧ',
        AppLanguage.bengali: 'আপনার কাছে জনপ্রিয়',
        AppLanguage.telugu: 'మీ దగ్గర ప్రాచుర్యం',
        AppLanguage.tamil: 'உங்களுக்கு அருகில் பிரபலமானவை',
      },
    };
    return translations[key]?[_language] ?? key;
  }

  bool isFavourite(String foodId) => _favouriteFoodIds.contains(foodId);

  Future<void> toggleFavourite(String foodId) async {
    if (!_favouriteFoodIds.add(foodId)) _favouriteFoodIds.remove(foodId);
    await _store.writeFavourites(_favouriteFoodIds.toList());
    notifyListeners();
  }

  Future<String?> addToCart(
    FoodItem food, {
    int quantity = 1,
    List<FoodAddon> addons = const <FoodAddon>[],
    String note = '',
  }) async {
    if (_cart.isNotEmpty && _cart.first.food.restaurantId != food.restaurantId) {
      return 'Your cart contains items from another restaurant. Clear it before adding this item.';
    }
    final index = _cart.indexWhere((item) => item.food.id == food.id);
    if (index >= 0) {
      final sameConfiguration =
          _cart[index].addons.map((item) => item.id).join(',') ==
                  addons.map((item) => item.id).join(',') &&
              _cart[index].note == note;
      if (sameConfiguration) {
        _cart[index] = _cart[index].copyWith(
          quantity: _cart[index].quantity + quantity,
        );
      } else {
        _cart.add(
          CartItem(food: food, quantity: quantity, addons: addons, note: note),
        );
      }
    } else {
      _cart.add(
        CartItem(food: food, quantity: quantity, addons: addons, note: note),
      );
    }
    await _persistCart();
    notifyListeners();
    return null;
  }

  Future<void> setCartQuantity(String foodId, int quantity) async {
    final index = _cart.indexWhere((item) => item.food.id == foodId);
    if (index < 0) return;
    if (quantity <= 0) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].copyWith(quantity: quantity);
    }
    if (_cart.isEmpty) _appliedOfferCode = null;
    await _persistCart();
    notifyListeners();
  }

  Future<void> clearCart() async {
    _cart.clear();
    _appliedOfferCode = null;
    await _persistCart();
    notifyListeners();
  }

  String? applyOffer(String code) {
    final normalized = code.trim().toUpperCase();
    final matches = offers.where((offer) => offer.code == normalized);
    if (matches.isEmpty) return 'This coupon code is not valid.';
    if (subtotal < matches.first.minimumOrder) {
      return 'Add items worth ₹${matches.first.minimumOrder.toStringAsFixed(0)} to use this coupon.';
    }
    _appliedOfferCode = normalized;
    notifyListeners();
    return null;
  }

  void removeOffer() {
    _appliedOfferCode = null;
    notifyListeners();
  }

  Future<void> addAddress({
    required String label,
    required String addressLine,
    required String city,
    required String pincode,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final shouldDefault = _addresses.isEmpty;
    _addresses.add(
      DeliveryAddress(
        id: id,
        label: label.trim(),
        addressLine: addressLine.trim(),
        city: city.trim(),
        pincode: pincode.trim(),
        isDefault: shouldDefault,
      ),
    );
    await _persistAddresses();
    notifyListeners();
  }

  Future<void> setDefaultAddress(String id) async {
    for (var index = 0; index < _addresses.length; index++) {
      _addresses[index] = _addresses[index].copyWith(
        isDefault: _addresses[index].id == id,
      );
    }
    await _persistAddresses();
    notifyListeners();
  }

  Future<void> removeAddress(String id) async {
    _addresses.removeWhere((address) => address.id == id);
    if (_addresses.isNotEmpty && !_addresses.any((address) => address.isDefault)) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
    await _persistAddresses();
    notifyListeners();
  }

  Future<FoodOrder?> placeOrder({required String paymentMethod}) async {
    if (_cart.isEmpty || defaultAddress == null) return null;
    final restaurant = DemoData.restaurantById(_cart.first.food.restaurantId);
    final order = FoodOrder(
      id: 'FD${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
      items: List<CartItem>.from(_cart),
      restaurantName: restaurant.name,
      address: defaultAddress!.fullAddress,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tax: tax,
      discount: discount,
      total: grandTotal,
      paymentMethod: paymentMethod,
      status: 'Preparing',
      createdAt: DateTime.now(),
    );
    if (paymentMethod == 'Wallet' && _walletBalance >= grandTotal) {
      _walletBalance -= grandTotal;
      await _store.setWalletBalance(_walletBalance);
    }
    _orders.add(order);
    _cart.clear();
    _appliedOfferCode = null;
    await _persistOrders();
    await _persistCart();
    notifyListeners();
    return order;
  }

  Future<void> cancelOrder(String id) async {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index < 0) return;
    _orders[index] = _orders[index].copyWith(status: 'Cancelled');
    await _persistOrders();
    notifyListeners();
  }

  Future<String?> reorder(FoodOrder order) async {
    if (_cart.isNotEmpty) return 'Clear your current cart before reordering.';
    _cart.addAll(order.items);
    await _persistCart();
    _shellIndex = 0;
    notifyListeners();
    return null;
  }

  Future<void> _persistCart() =>
      _store.writeCart(_cart.map((item) => item.toJson()).toList());
  Future<void> _persistOrders() =>
      _store.writeOrders(_orders.map((order) => order.toJson()).toList());
  Future<void> _persistAddresses() =>
      _store.writeAddresses(_addresses.map((address) => address.toJson()).toList());
}
