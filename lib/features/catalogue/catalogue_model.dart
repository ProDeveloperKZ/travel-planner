import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repository, {String? initialRegion})
    : _region = initialRegion ?? 'All';

  final CountryRepository _repository;

  bool _loading = false;
  ApiException? _error;
  List<Country> _items = const [];
  bool _fromCache = false;
  DateTime? _cacheSavedAt;
  String _query = '';
  String _region;
  Timer? _debounce;
  int _requestId = 0;

  bool get loading => _loading;
  ApiException? get error => _error;
  List<Country> get items => _items;
  bool get fromCache => _fromCache;
  DateTime? get cacheSavedAt => _cacheSavedAt;
  String get query => _query;
  String get region => _region;

  Future<void> load() async {
    final id = ++_requestId;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final trimmedQuery = _query.trim();
      final result = switch (trimmedQuery) {
        '' when _region == 'All' => await _repository.getAll(),
        '' => (
          items: await _repository.filterByRegion(_region),
          fromCache: false,
          savedAt: null,
        ),
        _ => (
          items: await _repository.searchByName(trimmedQuery),
          fromCache: false,
          savedAt: null,
        ),
      };
      if (id != _requestId) return;
      _items = result.items;
      _fromCache = result.fromCache;
      _cacheSavedAt = result.savedAt;
    } on ApiException catch (e) {
      if (id != _requestId) return;
      _error = e;
    } finally {
      if (id == _requestId) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void setQueryDebounced(String value) {
    _query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      unawaited(load());
    });
  }

  Future<void> submitSearch(String value) {
    _debounce?.cancel();
    _query = value;
    return load();
  }

  Future<void> setRegion(String region) {
    _debounce?.cancel();
    _query = '';
    _region = region;
    return load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
