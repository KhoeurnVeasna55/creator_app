class FirebaseInitStatus {
  final bool isConnected;
  final bool isInitialized;
  final bool isInitializing;
  final int attempts;
  final Object? lastError;

  const FirebaseInitStatus({
    required this.isConnected,
    required this.isInitialized,
    required this.isInitializing,
    required this.attempts,
    required this.lastError,
  });

  FirebaseInitStatus copyWith({
    bool? isConnected,
    bool? isInitialized,
    bool? isInitializing,
    int? attempts,
    Object? lastError = const _NoChange(),
  }) {
    return FirebaseInitStatus(
      isConnected: isConnected ?? this.isConnected,
      isInitialized: isInitialized ?? this.isInitialized,
      isInitializing: isInitializing ?? this.isInitializing,
      attempts: attempts ?? this.attempts,
      lastError: lastError is _NoChange ? this.lastError : lastError,
    );
  }

  static const initial = FirebaseInitStatus(
    isConnected: false,
    isInitialized: false,
    isInitializing: false,
    attempts: 0,
    lastError: null,
  );
}

class _NoChange {
  const _NoChange();
}
