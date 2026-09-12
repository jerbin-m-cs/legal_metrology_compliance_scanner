/// Maps technical error strings to user-friendly messages.
///
/// We never want to show a raw exception to a user. This helper turns
/// common failure modes into short, actionable messages.
class ErrorMessages {
  ErrorMessages._();

  static String friendly(Object error) {
    final s = error.toString().toLowerCase();

    if (s.contains('timeout') || s.contains('timed out')) {
      return 'The server took too long to respond. Check your connection and retry.';
    }
    if (s.contains('socket') || s.contains('network') || s.contains('connection')) {
      return 'Network unreachable. Make sure the phone is online.';
    }
    if (s.contains('permission')) {
      return 'Permission was denied. Open Settings to allow access.';
    }
    if (s.contains('file') && s.contains('not found')) {
      return 'The captured image could not be read. Try capturing again.';
    }
    if (s.contains('location')) {
      return 'Location is unavailable. You can still continue without it.';
    }
    if (s.contains('unsupported')) {
      return 'This feature is not supported on this device.';
    }
    // Fallback — do not expose the raw exception to the user.
    return 'Something went wrong. Please try again.';
  }
}