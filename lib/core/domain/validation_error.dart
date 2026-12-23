/// Why a value object rejected its input.
///
/// Returned as a code (not a sentence) so the presentation layer can render
/// it in the user's language.
enum ValidationError {
  required,
  tooShort,
  tooLong,
  invalidCharacters,
  invalidFormat,
  belowMinimum,
  aboveMaximum,
}
