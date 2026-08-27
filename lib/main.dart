import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: RefugioApp()));
}

class RefugioApp extends StatelessWidget {
  const RefugioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Refugio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // El handoff solo define un set de pantallas (claro). Las pantallas
      // "siempre oscuras" (cámara, procesando, sheet de Detalle, emergencia)
      // ya están coloreadas a mano en hex literal por diseño, no por modo
      // oscuro del sistema — fijar ThemeMode.light evita que un par de
      // lookups dinámicos de Theme.of(context) (nav bar, RefugioSafety)
      // se desincronicen del resto si el SO/navegador prefiere oscuro.
      // AppTheme.dark() y RefugioSafety.dark quedan listos para cuando el
      // cliente defina mockups de modo oscuro de verdad.
      themeMode: ThemeMode.light,
      routerConfig: appRouter,
    );
  }
}
