/// Runtime configuration injected via `--dart-define`.
/// Never hard-code secrets or project keys in source files.
class AppConfig {
  const AppConfig._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const mapsApiKey = String.fromEnvironment('MAPS_API_KEY');
  static const authRedirectUrl = 'com.coople.app://login-callback';
  static const depositLabel = String.fromEnvironment(
    'COOPLE_DEPOSIT_LABEL',
    defaultValue: '[₹99]',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  static bool get hasMapsApiKey => mapsApiKey.isNotEmpty;
}
