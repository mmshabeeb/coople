import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import 'core/routing/app_router.dart';
import 'core/theme/coople_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  runApp(const ProviderScope(child: CoopleApp()));
}

class CoopleApp extends ConsumerStatefulWidget {
  const CoopleApp({super.key});

  @override
  ConsumerState<CoopleApp> createState() => _CoopleAppState();
}

class _CoopleAppState extends ConsumerState<CoopleApp> {
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    final appLinks = AppLinks();

    // Handle the link that launched the app cold (OAuth callback)
    final initialUri = await appLinks.getInitialLink();
    if (initialUri != null) {
      _handleUri(initialUri);
    }

    // Handle links while app is already running in foreground/background
    _linkSub = appLinks.uriLinkStream.listen(_handleUri);
  }

  void _handleUri(Uri uri) {
    if (uri.scheme == 'com.coople.app') {
      // Let Supabase exchange the PKCE code first, then route
      if (AppConfig.isSupabaseConfigured) {
        Supabase.instance.client.auth.getSessionFromUrl(uri);
      }
      final router = ref.read(appRouterProvider);
      router.go('/auth/callback');
    }
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Coople',
      debugShowCheckedModeBanner: false,
      theme: CoopleTheme.dark(),
      routerConfig: router,
    );
  }
}
