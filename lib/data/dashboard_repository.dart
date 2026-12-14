import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/debug_flags.dart';
import '../domain/models.dart';
import 'dashboard_dto.dart';
import 'seed_activities.dart';

/// Where the dashboard comes from. A real API client would implement the
/// same methods; screens and controllers only know this interface.
abstract class DashboardRepository {
  Future<Dashboard> load();
  Future<void> setCardInWallet(bool inWallet);
  Future<void> setCardStatus(CardStatus status);
  Future<void> setIdentityStatus(IdentityStatus status);
}

class DashboardLoadException implements Exception {
  const DashboardLoadException(this.message);
  final String message;

  @override
  String toString() => 'DashboardLoadException: $message';
}

/// Loads the bundled JSON after a simulated network delay.
///
/// Wallet, card and identity changes made by flows A and B are kept here,
/// so pull to refresh does not undo them.
class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    required DebugFlags flags,
    this.delay = const Duration(milliseconds: 1200),
    AssetBundle? bundle,
    DateTime Function()? clock,
  }) : _flags = flags,
       _bundle = bundle ?? rootBundle,
       _clock = clock ?? DateTime.now;

  final DebugFlags _flags;
  final AssetBundle _bundle;
  final DateTime Function() _clock;
  final Duration delay;

  bool _cardInWallet = false;
  CardStatus? _cardStatus;
  IdentityStatus _identityStatus = IdentityStatus.notStarted;
  List<Activity>? _activities;

  static const assetPath = 'assets/data/dashboard.json';
  static const activityCount = 1000;

  @override
  Future<Dashboard> load() async {
    await Future<void>.delayed(delay);
    if (_flags.dashboardFails) {
      throw const DashboardLoadException('Simulated failure (debug switch)');
    }
    final text = await _bundle.loadString(assetPath, cache: false);
    final json = jsonDecode(text) as Map<String, dynamic>;
    final dto = DashboardDto.fromJson(json);
    _activities ??= generateActivities(activityCount, now: _clock());
    return dto.toDomain(
      cardInWallet: _cardInWallet,
      cardStatusOverride: _cardStatus,
      identityStatus: _identityStatus,
      activities: _activities!,
    );
  }

  @override
  Future<void> setCardInWallet(bool inWallet) async => _cardInWallet = inWallet;

  @override
  Future<void> setCardStatus(CardStatus status) async => _cardStatus = status;

  @override
  Future<void> setIdentityStatus(IdentityStatus status) async => _identityStatus = status;
}
