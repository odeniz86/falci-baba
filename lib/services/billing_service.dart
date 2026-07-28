import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../config/subscription_plans.dart';

/// Google Play / App Store abonelik servisi.
class BillingService {
  BillingService();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  bool available = false;
  bool loadingProducts = false;
  String? lastError;
  final Map<String, ProductDetails> products = {};

  static const _premiumKey = 'is_premium_v1';
  static const _premiumProductKey = 'premium_product_id_v1';

  Set<String> get productIds =>
      SubscriptionCatalog.plans.map((p) => p.playProductId).toSet();

  Future<void> init({
    required void Function(bool isPremium, String? productId) onPremiumChanged,
  }) async {
    available = await _iap.isAvailable();
    if (!available) {
      debugPrint('BillingService: mağaza yok (emülatör / Play hesabı).');
      // Mock / yerel: kayıtlı premium bayrağını yükle
      final local = await loadLocalPremium();
      onPremiumChanged(local.$1, local.$2);
      return;
    }

    _sub?.cancel();
    _sub = _iap.purchaseStream.listen(
      (purchases) => _onPurchases(purchases, onPremiumChanged),
      onError: (Object e) {
        lastError = e.toString();
        debugPrint('BillingService purchaseStream hata: $e');
      },
    );

    await refreshProducts();
    await restorePurchases(onPremiumChanged: onPremiumChanged);
  }

  Future<void> refreshProducts() async {
    if (!available) return;
    loadingProducts = true;
    lastError = null;
    try {
      final response = await _iap.queryProductDetails(productIds);
      products
        ..clear()
        ..addEntries(
          response.productDetails.map((p) => MapEntry(p.id, p)),
        );
      if (response.notFoundIDs.isNotEmpty) {
        debugPrint(
          'BillingService bulunamayan ürünler: ${response.notFoundIDs}',
        );
      }
    } catch (e) {
      lastError = e.toString();
      debugPrint('BillingService queryProductDetails: $e');
    } finally {
      loadingProducts = false;
    }
  }

  ProductDetails? productForPlan(SubscriptionPlan plan) =>
      products[plan.playProductId];

  /// Mağaza fiyatı varsa onu göster; yoksa katalog fiyatı.
  String displayPrice(SubscriptionPlan plan) {
    final p = productForPlan(plan);
    if (p != null && p.price.isNotEmpty) return p.price;
    return plan.priceLabel;
  }

  Future<(bool, String?)> loadLocalPremium() async {
    final prefs = await SharedPreferences.getInstance();
    final on = prefs.getBool(_premiumKey) ?? false;
    final id = prefs.getString(_premiumProductKey);
    return (on, id);
  }

  Future<void> saveLocalPremium(bool value, {String? productId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, value);
    if (productId != null && productId.isNotEmpty) {
      await prefs.setString(_premiumProductKey, productId);
    } else if (!value) {
      await prefs.remove(_premiumProductKey);
    }
  }

  Future<bool> buy(SubscriptionPlan plan) async {
    lastError = null;

    // Sadece mock/deneme sürümünde ödeme olmadan premium açılır.
    if (AppConfig.useMock) {
      await saveLocalPremium(true, productId: plan.playProductId);
      return true;
    }

    if (!available) {
      lastError =
          'Google Play Faturalandırma bu cihazda yok. '
          'Uygulamayı Play Store’dan yükleyip tekrar dene.';
      return false;
    }

    var details = productForPlan(plan);
    if (details == null) {
      await refreshProducts();
      details = productForPlan(plan);
    }
    if (details == null) {
      lastError =
          'Abonelik ürünü Play’de henüz yok veya yayında değil. '
          'Ürün ID: ${plan.playProductId}';
      return false;
    }

    final param = PurchaseParam(productDetails: details);
    try {
      // Abonelikler de buyNonConsumable / buyConsumable değil —
      // Android'de subscription queryProductDetails + buyNonConsumable kullanılır
      // (plugin aboneliği ProductDetails üzerinden yönetir).
      final ok = await _iap.buyNonConsumable(purchaseParam: param);
      if (!ok) {
        lastError = 'Satın alma başlatılamadı.';
      }
      return ok;
    } catch (e) {
      lastError = e.toString();
      debugPrint('BillingService buy hata: $e');
      return false;
    }
  }

  Future<void> restorePurchases({
    required void Function(bool isPremium, String? productId) onPremiumChanged,
  }) async {
    if (!available) {
      final local = await loadLocalPremium();
      onPremiumChanged(local.$1, local.$2);
      return;
    }
    try {
      await _iap.restorePurchases();
    } catch (e) {
      lastError = e.toString();
      debugPrint('BillingService restore: $e');
      final local = await loadLocalPremium();
      onPremiumChanged(local.$1, local.$2);
    }
  }

  Future<void> _onPurchases(
    List<PurchaseDetails> purchases,
    void Function(bool isPremium, String? productId) onPremiumChanged,
  ) async {
    var entitled = false;
    String? activeId;

    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.error) {
        lastError = purchase.error?.message ?? 'Satın alma hatası';
        debugPrint('Billing purchase error: ${purchase.error}');
      }

      final isSubProduct = productIds.contains(purchase.productID);
      if (!isSubProduct) continue;

      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        entitled = true;
        activeId = purchase.productID;
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }

    if (entitled) {
      await saveLocalPremium(true, productId: activeId);
      onPremiumChanged(true, activeId);
    }
  }

  /// Test / iptal sonrası yerel bayrağı düşürmek için.
  Future<void> clearLocalPremium() async {
    await saveLocalPremium(false);
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}
