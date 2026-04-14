import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'user_prefs.dart';

mixin CheckUser {
  Future<bool> checkUserSubscription({
    VoidCallback? onSuccess,
    VoidCallback? onFailed,
    bool forceRefresh = false, // Add option to skip cache invalidation
  }) async {
    try {
      if (forceRefresh) {
        await Purchases.invalidateCustomerInfoCache();
      }

      final customerInfo = await Purchases.getCustomerInfo();
      final activeEntitlements = customerInfo.entitlements.active;

      debugPrint('🔄 RevenueCat Entitlements: $activeEntitlements');
      debugPrint('📅 Latest Expiration: ${customerInfo.latestExpirationDate}');

      //final isActuallySubscribed = true;
      final isActuallySubscribed = activeEntitlements.values.any((entitlement) => entitlement.isActive);
      await UserPrefs.setStatusUser(isActuallySubscribed);

      if (isActuallySubscribed) {
        debugPrint('✅ User has active subscription');
        onSuccess?.call();
      } else {
        debugPrint('❌ User has NO active subscription');
        onFailed?.call();
      }

      return isActuallySubscribed;
    } on PlatformException catch (e) {
      debugPrint('⚠️ PlatformException: ${e.message}');
    } catch (e) {
      debugPrint('⚠️ Unknown error: $e');
    }

    final fallbackStatus = UserPrefs.getStatusUser() ?? false;
    debugPrint('🔁 Using fallback subscription status: $fallbackStatus');
    fallbackStatus ? onSuccess?.call() : onFailed?.call();
    return fallbackStatus;
  }
}

