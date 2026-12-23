import 'dart:math';

/// Identifies one booking attempt, so the server can recognise a retry of
/// a request it has already handled and answer it without booking again.
///
/// Generated on the device as a random UUID (version 4). 122 random bits
/// make two attempts sharing a key practically impossible.
final class IdempotencyKey {
  const IdempotencyKey._(this.value);

  factory IdempotencyKey(String raw) {
    if (!_pattern.hasMatch(raw)) {
      throw ArgumentError.value(raw, 'raw', 'Invalid idempotency key');
    }
    return IdempotencyKey._(raw);
  }

  /// A new random key. Pass [random] only in tests that need a fixed one.
  factory IdempotencyKey.generate([Random? random]) {
    final rng = random ?? _secure;
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
    final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')];
    return IdempotencyKey._(
      '${hex.sublist(0, 4).join()}-${hex.sublist(4, 6).join()}-'
      '${hex.sublist(6, 8).join()}-${hex.sublist(8, 10).join()}-'
      '${hex.sublist(10).join()}',
    );
  }

  static final Random _secure = Random.secure();
  static final RegExp _pattern = RegExp(r'^[A-Za-z0-9_-]{8,64}$');

  final String value;

  @override
  bool operator ==(Object other) =>
      other is IdempotencyKey && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
