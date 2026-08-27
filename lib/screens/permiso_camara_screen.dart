import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_dimens.dart';
import '../widgets/common.dart';

class PermisoCamaraScreen extends StatelessWidget {
  const PermisoCamaraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9F9),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screenH),
          child: Column(
            children: [
              const SizedBox(height: AppSpace.xxl),
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: const Color(0xFFB4E9F3), borderRadius: BorderRadius.circular(28)),
                child: const Icon(Icons.photo_camera_outlined, size: 44, color: Color(0xFF00363F)),
              ),
              const SizedBox(height: AppSpace.lg),
              const Text(
                'Necesitamos la cámara para ver tu espacio',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'SourceSans3', fontSize: 28, height: 1.2, fontWeight: FontWeight.w700, color: Color(0xFF101A1C)),
              ),
              const SizedBox(height: AppSpace.sm),
              const Text(
                'La usamos para reconstruir el modelo 3D del cuarto y encontrar tus puntos seguros.',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'SourceSans3', fontSize: 16, height: 1.55, color: Color(0xFF404C4E)),
              ),
              const SizedBox(height: AppSpace.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadius.rLg,
                  border: Border.all(color: const Color(0xFFDCE4E5)),
                ),
                child: Column(
                  children: const [
                    _FilaCheck('Se usa solo mientras escaneas'),
                    SizedBox(height: 14),
                    _FilaCheck('El modelo se guarda en tu teléfono'),
                    SizedBox(height: 14),
                    _FilaCheck('Puedes revocar el permiso cuando quieras'),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(onPressed: () => context.go('/login'), child: const Text('Permitir cámara')),
              ),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Más tarde', style: TextStyle(fontFamily: 'SourceSans3', fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF404C4E))),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilaCheck extends StatelessWidget {
  const _FilaCheck(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CheckCircle(color: Color(0xFF0F7A3D), onColor: Colors.white),
        const SizedBox(width: 12),
        Expanded(
          child: Text(texto, style: const TextStyle(fontFamily: 'SourceSans3', fontSize: 14.5, height: 1.45, color: Color(0xFF101A1C))),
        ),
      ],
    );
  }
}
