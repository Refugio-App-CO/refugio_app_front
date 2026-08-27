import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/seed_data.dart';
import '../state/app_providers.dart';
import '../theme/app_dimens.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _correoCtrl = TextEditingController();
  final _claveCtrl = TextEditingController();
  final _claveFocus = FocusNode();
  bool _verClave = false;
  bool _cargando = false;
  bool _error = false;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _claveCtrl.dispose();
    _claveFocus.dispose();
    super.dispose();
  }

  bool get _puedeEnviar => _correoCtrl.text.trim().isNotEmpty && _claveCtrl.text.isNotEmpty;

  void _limpiarError() {
    if (_error) setState(() => _error = false);
  }

  Future<void> _enviar() async {
    if (!_puedeEnviar || _cargando) return;
    setState(() => _cargando = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final correoOk = _correoCtrl.text.trim().toLowerCase() == demoCorreo;
    final claveOk = _claveCtrl.text == demoClave;
    if (correoOk && claveOk) {
      ref.read(sesionProvider.notifier).state = true;
      context.go('/home');
    } else {
      setState(() {
        _cargando = false;
        _error = true;
      });
    }
  }

  void _reintentar() {
    setState(() {
      _claveCtrl.clear();
      _error = false;
    });
  }

  void _explorarSinCuenta() {
    ref.read(sesionProvider.notifier).state = false;
    context.go('/home');
  }

  void _loginSocial() {
    ref.read(sesionProvider.notifier).state = true;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9F9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpace.screenH, AppSpace.xl, AppSpace.screenH, AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Entrar a Refugio', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 30, height: 1.15, fontWeight: FontWeight.w700, color: Color(0xFF101A1C))),
              const SizedBox(height: 8),
              const Text(
                'Tu cuenta guarda los lugares escaneados y los sincroniza si cambias de teléfono.',
                style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15.5, height: 1.5, color: Color(0xFF404C4E)),
              ),
              const SizedBox(height: AppSpace.lg),
              AnimatedSize(
                duration: AppMotion.base,
                child: _error
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.md),
                        child: _BannerError(onReintentar: _reintentar),
                      )
                    : const SizedBox.shrink(),
              ),
              _Campo(
                label: 'Correo',
                controller: _correoCtrl,
                hint: 'tu@correo.com',
                error: _error,
                onChanged: (_) => _limpiarError(),
                onSubmitted: (_) => _claveFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpace.sm),
              _Campo(
                label: 'Contraseña',
                controller: _claveCtrl,
                focusNode: _claveFocus,
                hint: 'tu contraseña',
                obscure: !_verClave,
                error: _error,
                onChanged: (_) => _limpiarError(),
                onSubmitted: (_) => _enviar(),
                accesorio: TextButton(
                  onPressed: () => setState(() => _verClave = !_verClave),
                  child: Text(_verClave ? 'Ocultar' : 'Ver', style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF14606E))),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Demo · clave 1234', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 12.5, color: Color(0xFF6D7A7C))),
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(minimumSize: Size.zero, padding: EdgeInsets.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                      child: const Text('¿Olvidaste tu contraseña?', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF14606E))),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _puedeEnviar && !_cargando ? _enviar : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: _cargando ? const Color(0xFF0E4A55) : (_puedeEnviar ? const Color(0xFF14606E) : const Color(0xFF9FB0B2)),
                    disabledBackgroundColor: const Color(0xFF9FB0B2),
                  ),
                  child: _cargando
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white, backgroundColor: Color(0x33FFFFFF)),
                            ),
                            const SizedBox(width: 10),
                            const Text('Verificando…', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                          ],
                        )
                      : const Text('Iniciar sesión'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 22),
                child: Row(
                  children: const [
                    Expanded(child: Divider(color: Color(0xFFDCE4E5))),
                    Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('o', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 13, color: Color(0xFF6D7A7C)))),
                    Expanded(child: Divider(color: Color(0xFFDCE4E5))),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: _loginSocial,
                  style: OutlinedButton.styleFrom(backgroundColor: Colors.white, side: const BorderSide(color: Color(0xFFDCE4E5), width: 1.5)),
                  icon: const Icon(Icons.g_mobiledata, color: Color(0xFF101A1C)),
                  label: const Text('Continuar con Google', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF101A1C))),
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: _loginSocial,
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF101A1C)),
                  icon: const Icon(Icons.apple, color: Colors.white),
                  label: const Text('Continuar con Apple', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(onPressed: _explorarSinCuenta, child: const Text('Explorar sin cuenta')),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sin cuenta puedes escanear un lugar; no se sincroniza.',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'SourceSans3', fontSize: 12.5, color: Color(0xFF6D7A7C)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({
    required this.label,
    required this.controller,
    required this.hint,
    this.focusNode,
    this.obscure = false,
    this.error = false,
    this.accesorio,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final bool obscure;
  final bool error;
  final Widget? accesorio;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.rMd,
        border: Border.all(color: error ? const Color(0xFFB3261E) : const Color(0xFF6D7A7C), width: error ? 2 : 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 11.5, color: Color(0xFF404C4E))),
                TextField(
                  controller: controller,
                  focusNode: focusNode,
                  obscureText: obscure,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 16, color: Color(0xFF101A1C)),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    hintText: hint,
                    hintStyle: const TextStyle(fontFamily: 'SourceSans3', fontSize: 16, color: Color(0xFFA9B7B9)),
                  ),
                ),
              ],
            ),
          ),
          ?accesorio,
        ],
      ),
    );
  }
}

class _BannerError extends StatelessWidget {
  const _BannerError({required this.onReintentar});
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFFFCE9E7), borderRadius: AppRadius.rMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_rounded, color: Color(0xFFB3261E), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontFamily: 'SourceSans3', fontSize: 14, height: 1.4, color: Color(0xFF101A1C)),
                    children: [
                      TextSpan(text: 'Esos datos no coinciden. ', style: TextStyle(fontWeight: FontWeight.w700)),
                      TextSpan(text: 'Revisa el correo y la contraseña de tu cuenta.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: FilledButton(
              onPressed: onReintentar,
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB3261E), minimumSize: const Size(0, 38), padding: const EdgeInsets.symmetric(horizontal: 16)),
              child: const Text('Reintentar', style: TextStyle(fontSize: 13.5)),
            ),
          ),
        ],
      ),
    );
  }
}
