// firebase_init_provider.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:creator_shop_app/firebase_options.dart';
import 'package:creator_shop_app/services/firebase_network/model/firebase_initstatus_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';



final firebaseInitProvider =
    NotifierProvider<FirebaseInitNotifier, FirebaseInitStatus>(
      FirebaseInitNotifier.new,
    );

class FirebaseInitNotifier extends Notifier<FirebaseInitStatus> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectSub;
  Timer? _retryTimer;

  @override
  FirebaseInitStatus build() {
    // 1) set initial state
    final initial = FirebaseInitStatus.initial;

    // 2) cleanup
    ref.onDispose(() {
      _connectSub?.cancel();
      _retryTimer?.cancel();
    });

    // 3) IMPORTANT: schedule side-effects AFTER build returns
    Future.microtask(() async {
      await _startConnectivityWatcher();
      _startRetryLoop();
      await _tryInitialize();
    });

    return initial;
  }

  Future<void> _startConnectivityWatcher() async {
    final initialResults = await _connectivity
        .checkConnectivity(); // List<ConnectivityResult> on v6+
    final initiallyConnected = initialResults.any(
      (r) => r != ConnectivityResult.none,
    );
    state = state.copyWith(isConnected: initiallyConnected);

    _connectSub = _connectivity.onConnectivityChanged.listen((results) {
      final isNowConnected = results.any((r) => r != ConnectivityResult.none);
      final wasConnected = state.isConnected;

      if (isNowConnected != wasConnected) {
        state = state.copyWith(isConnected: isNowConnected);
      }

      if (isNowConnected && !state.isInitialized) {
        _tryInitialize();
      }
    });
  }

  Future<void> _tryInitialize() async {
    if (state.isInitialized || state.isInitializing || !state.isConnected)
      return;

    // idempotent
    if (Firebase.apps.isNotEmpty) {
      state = state.copyWith(
        isInitialized: true,
        isInitializing: false,
        lastError: null,
      );
      _cancelRetryLoop();
      return;
    }

    state = state.copyWith(isInitializing: true);

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      state = state.copyWith(
        isInitialized: true,
        isInitializing: false,
        lastError: null,
      );
      _cancelRetryLoop();
    } catch (e) {
      // if someone else finished init while we awaited
      if (Firebase.apps.isNotEmpty) {
        state = state.copyWith(
          isInitialized: true,
          isInitializing: false,
          lastError: null,
        );
        _cancelRetryLoop();
        return;
      }
      state = state.copyWith(
        isInitializing: false,
        attempts: state.attempts + 1,
        lastError: e,
      );
      _restartRetryLoop();
    }
  }

  void _startRetryLoop() {
    _retryTimer?.cancel();
    _retryTimer = Timer.periodic(Duration(seconds: _currentBackoffSeconds()), (
      _,
    ) {
      if (!state.isInitialized && state.isConnected) {
        _tryInitialize();
      }
    });
  }

  void _restartRetryLoop() => _startRetryLoop();
  void _cancelRetryLoop() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  int _currentBackoffSeconds() {
    final secs = 5 * (1 << state.attempts);
    return math.min(60, secs);
  }

  Future<void> retryNow() => _tryInitialize();
}
