import 'auth_check.dart';
import 'auth_check_repository.dart';

class AppSession {
  AppSession._();

  static final AppSession instance = AppSession._();

  final _repository = AuthCheckRepository();

  AuthCheck? _authCheck;
  Future<AuthCheck>? _loading;

  AuthCheck? get authCheck => _authCheck;

  Future<AuthCheck> ensureAuthCheck({bool forceRefresh = false}) async {
    if (!forceRefresh && _authCheck != null) {
      return _authCheck!;
    }

    if (!forceRefresh && _loading != null) {
      return _loading!;
    }

    _loading = _repository.fetch().then((value) {
      _authCheck = value;
      return value;
    }).whenComplete(() {
      _loading = null;
    });

    return _loading!;
  }

  void clear() {
    _authCheck = null;
    _loading = null;
  }
}
