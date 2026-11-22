import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../constants/constants.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../../theme/app_colors.dart';
import '../../../profile/ui/view_model/profile_view_model.dart';
import '../../model/benefit.dart';
import '../../model/product.dart';
import '../state/premium_state.dart';

part 'premium_view_model.g.dart';

final List<Benefit> benefits = [
  Benefit(
    icon: Icon(HugeIcons.strokeRoundedAlert01, color: AppColors.mono0),
    title: LocaleKeys.benefitTitle1.tr(),
    description: LocaleKeys.benefitDescription1.tr(),
  ),
  Benefit(
    icon: Icon(HugeIcons.strokeRoundedInfinity01, color: AppColors.mono0),
    title: LocaleKeys.benefitTitle2.tr(),
    description: LocaleKeys.benefitDescription2.tr(),
  ),
  Benefit(
    icon: Icon(HugeIcons.strokeRoundedChartHistogram, color: AppColors.mono0),
    title: LocaleKeys.benefitTitle3.tr(),
    description: LocaleKeys.benefitDescription3.tr(),
  ),
];

final List<Product> defaultProducts = [
  Product(
    title: LocaleKeys.monthly.tr(),
    description: LocaleKeys.monthlyDescription.tr(),
    currentPrice: '\$1.99',
    savePercent: 0,
    label: LocaleKeys.starter.tr(),
    identifier: Constants.premiumMonthly,
  ),
  Product(
    title: LocaleKeys.annual.tr(),
    description: LocaleKeys.annualDescription.tr(),
    currentPrice: '\$19.99',
    savePercent: 50,
    label: LocaleKeys.mostPopular.tr(),
    identifier: Constants.premiumAnnual,
  ),
  Product(
    title: LocaleKeys.lifetime.tr(),
    description: LocaleKeys.lifetimeDescription.tr(),
    currentPrice: '\$39.99',
    savePercent: 35,
    label: LocaleKeys.bestPrice.tr(),
    identifier: Constants.premiumLifeTime,
  ),
];

@riverpod
class PremiumViewModel extends _$PremiumViewModel {
  @override
  FutureOr<PremiumState> build() async {
    final defaultState = PremiumState(
      products: defaultProducts,
      selectedIndex: 1,
    );
    try {
      final Offerings offerings = await Purchases.getOfferings();
      final availablePackages = offerings.current?.availablePackages;

      if (availablePackages == null) {
        return defaultState;
      }

      final products = defaultProducts;
      for (var p in availablePackages) {
        switch (p.identifier) {
          case Constants.premiumMonthly:
            products[0] = products[0].copyWith(
              currentPrice: p.storeProduct.priceString,
            );
            break;
          case Constants.premiumAnnual:
            products[1] = products[1].copyWith(
              currentPrice: p.storeProduct.priceString,
            );
            break;
          case Constants.premiumLifeTime:
            products[2] = products[2].copyWith(
              currentPrice: p.storeProduct.priceString,
            );
            break;
          default:
        }
      }

      return PremiumState(
        products: products,
        availablePackages: availablePackages,
        selectedIndex: 1,
      );
    } catch (error) {
      return defaultState;
    }
  }

  Future<void> purchase() async {
    state = const AsyncValue.loading();
    try {
      final currentState = state.value!;
      if (currentState.availablePackages == null) {
        state = AsyncError(LocaleKeys.fetchOfferingsError.tr(), StackTrace.current);
        return;
      }

      final product = currentState.products[currentState.selectedIndex];
      final revenueCatPackage =
          currentState.availablePackages?.firstWhereOrNull(
        (p) => p.identifier == product.identifier,
      );

      if (revenueCatPackage == null) {
        state = AsyncError(LocaleKeys.packageNotFoundError.tr(), StackTrace.current);
        return;
      }

      final purchaseResult =
          await Purchases.purchase(PurchaseParams.package(revenueCatPackage));
      await ref.read(profileViewModelProvider.notifier).refreshProfile();
      if (!ref.mounted) return;

      state = AsyncData(currentState.copyWith(
        isPurchaseSuccessfully:
            purchaseResult.customerInfo.entitlements.active.isNotEmpty,
      ));
    } catch (error) {
      if (!ref.mounted) rethrow;
      state = AsyncError(LocaleKeys.purchaseError.tr(), StackTrace.current);
      rethrow;
    }
  }

  Future<void> restorePurchases() async {
    state = const AsyncValue.loading();
    try {
      final customerInfo = await Purchases.restorePurchases();
      await ref.read(profileViewModelProvider.notifier).refreshProfile();
      if (!ref.mounted) return;

      state = AsyncData(state.value!.copyWith(
        isRestoreSuccessfully: customerInfo.entitlements.active.isNotEmpty,
      ));
    } catch (error) {
      if (!ref.mounted) rethrow;
      state = AsyncError(LocaleKeys.restorePurchasesError.tr(), StackTrace.current);
      rethrow;
    }
  }

  void selectProduct(int index) {
    if (!state.isLoading) {
      state = AsyncData(state.value!.copyWith(selectedIndex: index));
    }
  }
}
