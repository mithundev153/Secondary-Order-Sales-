import 'package:flutter/foundation.dart';
import 'package:gbserp/core/local/local_storage.dart';

/// Whose orders and customers the app works with.
enum WorkScope {
  /// A salesperson: their own.
  own,

  /// A zonal manager: every order in their zone (orders whose Zonal Manager they are).
  zone,

  /// A divisional manager: every order in their division.
  division;

  /// A manager of an area rather than a salesperson: no new orders, the salesperson shown.
  bool get isArea => this != own;
}

/// The signed-in user's [WorkScope], remembered on the phone per user so the first screens of the
/// next launch already ask the server for the right orders. The profile (their role in Odoo) sets
/// it; the Odoo repository reads it on every list.
class UserScope extends ValueNotifier<WorkScope> {
  UserScope(this._storage) : super(WorkScope.own);

  final LocalStorage _storage;

  static String _key(int uid) => 'work_scope.$uid';

  int? _uid;
  Future<WorkScope>? _restoring;

  /// Bumped by [set], so a slower read from the phone never overwrites what the profile set.
  int _generation = 0;

  /// The scope of user [uid]: read from the phone once, then kept.
  Future<WorkScope> of(int uid) {
    if (_uid == uid && _restoring == null) return SynchronousFuture(value);
    if (_uid == uid) return _restoring!;
    _uid = uid;
    final generation = _generation;
    return _restoring = () async {
      WorkScope scope = WorkScope.own;
      try {
        final saved = await _storage.getData<String>(_key(uid));
        scope = WorkScope.values.where((s) => s.name == saved).firstOrNull ?? WorkScope.own;
      } catch (_) {}
      if (_uid != uid || generation != _generation) return value;
      value = scope;
      _restoring = null;
      return scope;
    }();
  }

  /// Sets and remembers user [uid]'s scope; listeners hear of a change.
  Future<void> set(int uid, WorkScope scope) async {
    _generation++;
    _uid = uid;
    _restoring = null;
    value = scope;
    try {
      await _storage.saveData<String>(_key(uid), scope.name);
    } catch (_) {}
  }
}
