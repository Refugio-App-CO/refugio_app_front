import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/aprender_screen.dart';
import '../screens/editar_screen.dart';
import '../screens/emergencia_screen.dart';
import '../screens/escaneo_listo_screen.dart';
import '../screens/escaneo_screen.dart';
import '../screens/home_screen.dart';
import '../screens/detalle_screen.dart';
import '../screens/login_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/perfil_screen.dart';
import '../screens/permiso_camara_screen.dart';
import '../screens/procesando_screen.dart';
import '../screens/resultado_screen.dart';
import '../screens/splash_screen.dart';
import '../widgets/home_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/onboarding/1', builder: (context, state) => const Onboarding1Screen()),
    GoRoute(path: '/onboarding/2', builder: (context, state) => const Onboarding2Screen()),
    GoRoute(path: '/onboarding/3', builder: (context, state) => const PermisoCamaraScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => HomeShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorKey,
          routes: [GoRoute(path: '/home', builder: (context, state) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/aprender', builder: (context, state) => const AprenderScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/perfil', builder: (context, state) => const PerfilScreen())],
        ),
      ],
    ),
    GoRoute(path: '/escaneo', builder: (context, state) => const EscaneoScreen()),
    GoRoute(path: '/escaneo/listo', builder: (context, state) => const EscaneoListoScreen()),
    GoRoute(path: '/escaneo/procesando', builder: (context, state) => const ProcesandoScreen()),
    GoRoute(
      path: '/escaneo/resultado/:id',
      builder: (context, state) => ResultadoScreen(lugarId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/lugares/:id',
      builder: (context, state) => DetalleScreen(
        lugarId: state.pathParameters['id']!,
        puntoInicial: int.tryParse(state.uri.queryParameters['punto'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/lugares/:id/editar',
      builder: (context, state) => EditarScreen(lugarId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/emergencia',
      builder: (context, state) => EmergenciaScreen(
        lugarId: state.uri.queryParameters['lugarId'],
        puntoN: int.tryParse(state.uri.queryParameters['punto'] ?? ''),
      ),
    ),
  ],
);
