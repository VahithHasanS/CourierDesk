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
    this.businessAddress = '',
    this.businessPhone = '',
    this.businessGstin = '',
  });

  final String businessName;

  /// Printed on bills/PDFs when set (Settings → Business profile, Q-04).
  final String businessAddress;
  final String businessPhone;
  final String businessGstin;

  /// Rate in basis points. Defaults to the owner-confirmed 25% (2500 bp)
  /// when nothing is stored; editable in Settings at any time (ADR-014).
  final int? commissionRateBp;

  final bool onboardingCompleted;

  bool get hasCommission => commissionRateBp != null && commissionRateBp! > 0;

  /// Second line printed under the business name on bills and PDFs.
  String get pdfBranchLine {
    final parts = <String>[
      if (businessAddress.trim().isNotEmpty) businessAddress.trim(),
      if (businessPhone.trim().isNotEmpty) businessPhone.trim(),
      if (businessGstin.trim().isNotEmpty) 'GSTIN ${businessGstin.trim()}',
    ];
    return parts.isEmpty ? 'Courier Service, Namakkal' : parts.join(' · ');
  }

  BusinessSetup copyWith({
    String? businessName,
    int? commissionRateBp,
    bool clearCommission = false,
    bool? onboardingCompleted,
    String? businessAddress,
    String? businessPhone,
    String? businessGstin,
  }) {
    return BusinessSetup(
      businessName: businessName ?? this.businessName,
      commissionRateBp: clearCommission
          ? null
          : (commissionRateBp ?? this.commissionRateBp),
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      businessAddress: businessAddress ?? this.businessAddress,
      businessPhone: businessPhone ?? this.businessPhone,
      businessGstin: businessGstin ?? this.businessGstin,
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
      businessAddress: _preferences.businessAddress,
      businessPhone: _preferences.businessPhone,
      businessGstin: _preferences.businessGSTIN,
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

  Future<void> setBusinessDetails({
    required String address,
    required String phone,
    required String gstin,
  }) async {
    final a = address.trim();
    final p = phone.trim();
    final g = gstin.trim();
    await _preferences.setBusinessAddress(a);
    await _preferences.setBusinessPhone(p);
    await _preferences.setBusinessGSTIN(g);
    state = state.copyWith(
      businessAddress: a,
      businessPhone: p,
      businessGstin: g,
    );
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
