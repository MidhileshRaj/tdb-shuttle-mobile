/// Source of "now" for business rules (departed trips, cancellability).
///
/// Injected everywhere instead of calling [DateTime.now] directly so rules
/// are deterministic in tests.
typedef Clock = DateTime Function();
