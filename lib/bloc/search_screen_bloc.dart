import 'dart:async';

import 'package:product_list/models/product.dart';
import 'package:product_list/services/product_services.dart';
import 'package:product_list/utils/base_bloc.dart';
import 'package:rxdart/rxdart.dart';

/// Logic for the search screen.
///
/// Each piece of state is its own [BehaviorSubject] so it can be read in
/// isolation. The debounce and the race guard live here too, so the view only
/// renders these streams and forwards user input — no `setState`.
class SearchScreenBloc extends BaseBloc {
  SearchScreenBloc(this._service);

  final ProductServices _service;

  static const Duration _debounce = Duration(milliseconds: 350);

  final _query = BehaviorSubject<String>.seeded('');
  final _results = BehaviorSubject<List<Product>>.seeded(const []);
  final _isLoading = BehaviorSubject<bool>.seeded(false);
  final _error = BehaviorSubject<Object?>.seeded(null);

  /// The current search text (empty ⇒ idle).
  Stream<String> get query => _query.stream;

  /// Products for the settled query.
  Stream<List<Product>> get results => _results.stream;

  /// True while a request is in flight.
  Stream<bool> get isLoading => _isLoading.stream;

  /// The failure of the last request, or `null`.
  Stream<Object?> get error => _error.stream;

  Timer? _debounceTimer;

  /// Monotonic token so a slow in-flight request can't overwrite the results
  /// of a newer query.
  int _requestId = 0;

  /// True once [dispose] has closed the subjects — guards async continuations
  /// that resolve after the view (and this bloc) are gone.
  bool get _closed => _isLoading.isClosed;

  /// Called on every keystroke — debounces, or clears when the field empties.
  void onQueryChanged(String value) {
    _debounceTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _reset();
      return;
    }
    _debounceTimer = Timer(_debounce, () => _runSearch(trimmed));
  }

  /// Runs a search immediately, skipping the debounce (category shortcuts and
  /// the error-state retry).
  void searchNow(String query) {
    _debounceTimer?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _reset();
      return;
    }
    _runSearch(trimmed);
  }

  /// Clears the field back to the idle state.
  void clear() => _reset();

  void _reset() {
    _debounceTimer?.cancel();
    _requestId++;
    _query.add('');
    _results.add(const []);
    _error.add(null);
    _isLoading.add(false);
  }

  Future<void> _runSearch(String query) async {
    final requestId = ++_requestId;
    // Flip loading on first so the body stays on the spinner while the other
    // fields update — no flash of stale results.
    _isLoading.add(true);
    _error.add(null);
    _query.add(query);
    try {
      final page = await _service.searchProductBy(name: query);
      if (_closed || requestId != _requestId) return;
      _results.add(page.products ?? const []);
      _isLoading.add(false); // last, so results are in place before it renders
    } catch (e) {
      if (_closed || requestId != _requestId) return;
      _error.add(e);
      _isLoading.add(false);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _query.close();
    _results.close();
    _isLoading.close();
    _error.close();
    super.dispose();
  }
}
