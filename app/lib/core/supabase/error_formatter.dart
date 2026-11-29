import 'package:supabase_flutter/supabase_flutter.dart';

/// Extracts plain-English messages from Supabase Auth / PostgREST errors
/// so database rules and validations surface directly to the user.
String formatAppError(Object error) {
  if (error is AuthException) {
    return error.message;
  }
  if (error is PostgrestException) {
    return error.message;
  }
  if (error is FormatException) {
    return error.message;
  }
  final text = error.toString();
  for (final prefix in const ['Exception: ', 'Bad state: ']) {
    if (text.startsWith(prefix)) {
      return text.substring(prefix.length);
    }
  }
  return text;
}
