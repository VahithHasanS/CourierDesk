import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/app_preferences.dart';
import '../providers/app_providers.dart';

@immutable
class BusinessSetup {
  const BusinessSetup({
    required this.businessName,
    required this.commissionRateBp,
    required this.onboardingCompleted,
  });

  final String businessName;

  /// Rate in basis points. Defaults to the owner-confirmed 25% (2500 bp)
  /// when nothing is stored; editable in Settings at any time (ADR-014).
  final int? commissionRateBp;

  final bool onboardingCompleted;

  bool get hasCommission => commissionRateBp != null && commissionRateBp! > 0;

  BusinessSetup copyWith({
    String? businessName,
    int? commissionRateBp,
    bool clearCommission = false,
    bool? onboardingCompleted,
  }) {
    return BusinessSetup(
      businessName: businessName ?? this.businessName,
      commissionRateBp: clearCommission
          ? null
          : (commissionRateBp ?? this.commissionRateBp),
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}

class SetupController extends Notifier<BusinessSetup> {
  late AppPreferences _preferences;

  @override
  BusinessSetup build() {
    _preferences = ref.watch(appPreferencesProvider);
    return BusinessSetup(
      businessName: _preferences.businessName,
      commissionRateBp: _preferences.commissionRateBp,
      onboardingCompleted: _preferences.onboardingCompleted,
    );
  }

  Future<void> completeOnboarding({
    required String businessName,
    required int? commissionRateBp,
  }) async {
    final trimmed = businessName.trim();
    if (trimmed.isNotEmpty) {
      await _preferences.setBusinessName(trimmed);
    }
    await _preferences.setCommissionRateBp(commissionRateBp);
    await _preferences.setOnboardingCompleted(true);
    state = state.copyWith(
      businessName: trimmed.isEmpty ? state.businessName : trimmed,
      commissionRateBp: commissionRateBp,
      clearCommission: commissionRateBp == null,
      onboardingCompleted: true,
    );
  }

  Future<void> setBusinessName(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    await _preferences.setBusinessName(trimmed);
    state = state.copyWith(businessName: trimmed);
  }

  Future<void> setCommissionRate(int? basisPoints) async {
    await _preferences.setCommissionRateBp(basisPoints);
    state = state.copyWith(
      commissionRateBp: basisPoints,
      clearCommission: basisPoints == null,
    );
  }
}

final setupControllerProvider =
    NotifierProvider<SetupController, BusinessSetup>(SetupController.new);
