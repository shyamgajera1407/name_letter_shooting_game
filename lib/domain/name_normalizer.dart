/// Pure functions for player name normalization, target letter extraction, and validation.
class NameNormalizer {
  NameNormalizer._();

  static const int minTargetLetters = 1;
  static const int maxTargetLetters = 12;

  /// Cleans and trims display name preserving user formatting.
  static String cleanDisplayName(String input) {
    return input.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Extracts uppercase target characters (A-Z only), ignoring spaces, numbers, and symbols.
  static String extractTargetLetters(String input) {
    final cleaned = input.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    if (cleaned.length > maxTargetLetters) {
      return cleaned.substring(0, maxTargetLetters);
    }
    return cleaned;
  }

  /// Returns true if the name produces 1 to 12 target letters.
  static bool isValid(String input) {
    final letters = input.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    return letters.length >= minTargetLetters &&
        letters.length <= maxTargetLetters;
  }

  /// Validates input and returns user-friendly error string, or null if valid.
  static String? validate(String? input) {
    if (input == null || input.trim().isEmpty) {
      return 'Please enter your username';
    }
    final letters = extractTargetLetters(input);
    if (letters.isEmpty) {
      return 'Username must contain letters (A-Z)';
    }
    if (letters.length < minTargetLetters) {
      return 'Name must contain at least $minTargetLetters letter';
    }
    final rawLetters = input.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    if (rawLetters.length > maxTargetLetters) {
      return 'Name cannot exceed $maxTargetLetters letters';
    }
    return null;
  }
}
