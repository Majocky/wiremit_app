import 'package:flutter/foundation.dart';

import '../../data/dashboard_repository.dart';
import '../../domain/models.dart';

enum LoadStatus { loading, error, loaded }

/// Dashboard state. Flows A and B report back through [markCardInWallet]
/// and [setIdentityStatus], so the dashboard and card screens update.
class DashboardController extends ChangeNotifier {
  DashboardController(this._repository);

  final DashboardRepository _repository;

  LoadStatus _status = LoadStatus.loading;
  Dashboard? _data;
  bool _refreshFailed = false;
  DateTime? _updatedAt;

  LoadStatus get status => _status;
  Dashboard? get data => _data;

  /// True when a pull to refresh failed but older data is still shown.
  bool get refreshFailed => _refreshFailed;
  DateTime? get updatedAt => _updatedAt;

  /// First load shows skeletons. A refresh keeps the current data on screen
  /// and only reports a failure, instead of replacing everything with an
  /// error page.
  Future<void> load() async {
    final hadData = _data != null;
    if (!hadData) {
      _status = LoadStatus.loading;
      notifyListeners();
    }
    try {
      _data = await _repository.load();
      _status = LoadStatus.loaded;
      _refreshFailed = false;
      _updatedAt = DateTime.now();
    } catch (_) {
      if (hadData) {
        _refreshFailed = true;
      } else {
        _status = LoadStatus.error;
      }
    }
    notifyListeners();
  }

  void dismissRefreshError() {
    _refreshFailed = false;
    notifyListeners();
  }

  Future<void> markCardInWallet({bool inWallet = true}) async {
    await _repository.setCardInWallet(inWallet);
    final current = _data;
    if (current == null) return;
    _data = current.copyWith(card: current.card.copyWith(inWallet: inWallet));
    notifyListeners();
  }

  Future<void> setCardStatus(CardStatus status) async {
    await _repository.setCardStatus(status);
    final current = _data;
    if (current == null) return;
    _data = current.copyWith(card: current.card.copyWith(status: status));
    notifyListeners();
  }

  Future<void> setIdentityStatus(IdentityStatus status) async {
    await _repository.setIdentityStatus(status);
    final current = _data;
    if (current == null) return;
    _data = current.copyWith(identityStatus: status);
    notifyListeners();
  }
}
