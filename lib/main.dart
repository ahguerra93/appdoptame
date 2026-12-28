import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_theme.dart';
import 'config/routing/router.dart';
import 'config/supabase_auth_callback.dart';
import 'config/supabase_config.dart';
import 'config/supabase_logging_client.dart';
import 'di/di.dart';
import 'features/auth/presentation/cubit/session_cubit.dart';
import 'features/auth/presentation/session_feedback.dart';
import 'features/pets/presentation/cubit/pet_favorite_actions_cubit.dart';

Future<void> main() => bootstrap(SupabaseConfig.environment);

@visibleForTesting
Future<void> bootstrap(SupabaseConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['Nunito', 'Outfit']) {
      final license = await rootBundle.loadString('licenses/$font-OFL.txt');
      yield LicenseEntryWithLineBreaks([font], license);
    }
  });
  if (!config.isValid) {
    runApp(
      const _StartupError(
        message: 'Configura la URL y la clave publicable de Supabase en .env.',
      ),
    );
    return;
  }

  final loggingClient = kDebugMode && config.logResponses
      ? SupabaseLoggingClient(
          http.Client(),
          supabaseUri: Uri.parse(config.url),
          log: debugPrint,
        )
      : null;
  final Supabase supabase;
  try {
    supabase = await Supabase.initialize(
      url: config.url,
      publishableKey: config.publishableKey,
      httpClient: loggingClient,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        detectSessionInUriPredicate: isSupabaseAuthCallback,
      ),
      debug: false,
    );
  } on Exception {
    loggingClient?.close();
    runApp(
      const _StartupError(
        message: 'No pudimos iniciar Appdóptame. Vuelve a abrir la aplicación.',
      ),
    );
    return;
  }
  initDependencies(supabase.client);
  runApp(MyApp(createSessionCubit: () => getIt<SessionCubit>()));
}

class MyApp extends StatefulWidget {
  const MyApp({required this.createSessionCubit, super.key});

  final SessionCubit Function() createSessionCubit;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final SessionCubit _session;
  late final PetFavoriteActionsCubit _favoriteActions;
  late final ValueNotifier<SessionState> _sessionState;
  late final StreamSubscription<SessionState> _sessionSubscription;
  late final AppLifecycleListener _lifecycle;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _session = widget.createSessionCubit();
    _favoriteActions = getIt<PetFavoriteActionsCubit>();
    _setFavoriteAccount(_session.state);
    _sessionState = ValueNotifier(_session.state);
    _sessionSubscription = _session.stream.listen((state) {
      _setFavoriteAccount(state);
      _sessionState.value = state;
    });
    _router = AppRouter.createRouter(sessionState: _sessionState);
    _session.start();
    _lifecycle = AppLifecycleListener(onResume: _session.refreshAccess);
  }

  void _setFavoriteAccount(SessionState state) {
    _favoriteActions.setAccount(switch (state) {
      SessionSignedIn(:final account, signingOut: false) => account.id,
      _ => null,
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_sessionSubscription.cancel());
    _router.dispose();
    _sessionState.dispose();
    unawaited(_favoriteActions.close());
    unawaited(_session.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _session),
        BlocProvider.value(value: _favoriteActions),
      ],
      child: MaterialApp.router(
        title: 'Appdóptame',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: _router,
        builder: (context, child) => SessionFeedback(child: child!),
      ),
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Appdóptame',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    home: Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(message, textAlign: TextAlign.center),
          ),
        ),
      ),
    ),
  );
}
