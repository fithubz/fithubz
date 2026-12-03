/// Thrown when user input or a plan is invalid.
///
/// The [message] is written for the user, so the UI can show it directly
/// (for example in a SnackBar).
class ValidationException implements Exception {
  const ValidationException(this.message);

  final String message;

  @override
  String toString() => 'ValidationException: $message';
}
