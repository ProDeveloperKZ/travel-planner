import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? initialToken})
    : _token = (initialToken == null || initialToken.isEmpty)
          ? null
          : initialToken;

  final SecureStore _store;

  String? _token;
  bool _loading = false;
  String? _error;

  bool get signedIn => _token != null && _token!.isNotEmpty;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> signIn({
    required String email,
    required String password,
    Future<String> Function(String email, String password)? onAuthenticate,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final issued = onAuthenticate != null
          ? await onAuthenticate(email, password)
          : await Future<String>.delayed(
              const Duration(milliseconds: 250),
              () => 'tp_tok_${email.trim().toLowerCase()}',
            );
      if (issued.trim().isEmpty) {
        _error = 'Authentication returned an empty token.';
        return false;
      }
      await _store.saveToken(issued);
      _token = issued;
      return true;
    } on Exception catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _token = null;
    notifyListeners();
    await _store.clear();
  }
}
