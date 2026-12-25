import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../config/app_config.dart';

class PurchaseService {
  final bool enableStorePlugin;
  final void Function() onUnlocked;

  StreamSubscription<List<PurchaseDetails>>? _subscription;
  ProductDetails? _product;
  bool _storeAvailable = false;

  PurchaseService({
    this.enableStorePlugin = true,
    required this.onUnlocked,
  });

  bool get storeAvailable => _storeAvailable;
  ProductDetails? get product => _product;
  String? get formattedPrice => _product?.price;

  Future<void> initialize() async {
    if (!enableStorePlugin || kIsWeb) return;
    try {
      final iap = InAppPurchase.instance;
      _storeAvailable = await iap.isAvailable();
      _subscription = iap.purchaseStream.listen(
        _onPurchaseUpdated,
        onError: (_) {},
      );
      if (_storeAvailable) {
        final response = await iap.queryProductDetails(
          {AppConfig.unlockBundleProductId},
        );
        if (response.productDetails.isNotEmpty) {
          _product = response.productDetails.first;
        }
      }
    } catch (_) {
      _storeAvailable = false;
    }
  }

  Future<bool> buyUnlockBundle() async {
    if (!enableStorePlugin || !_storeAvailable || _product == null) {
      return false;
    }
    try {
      final param = PurchaseParam(productDetails: _product!);
      return await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
    } catch (_) {
      return false;
    }
  }

  Future<bool> restorePurchases() async {
    if (!enableStorePlugin || !_storeAvailable) return false;
    try {
      await InAppPurchase.instance.restorePurchases();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID == AppConfig.unlockBundleProductId &&
          (purchase.status == PurchaseStatus.purchased ||
              purchase.status == PurchaseStatus.restored)) {
        onUnlocked();
      }
      if (purchase.pendingCompletePurchase) {
        try {
          await InAppPurchase.instance.completePurchase(purchase);
        } catch (_) {}
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}
