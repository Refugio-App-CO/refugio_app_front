import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/seed_data.dart';
import '../models/lugar.dart';

/// true si el usuario inició sesión (Google/Apple/demo). false = "Explorar
/// sin cuenta" — sigue pudiendo escanear, solo que no sincroniza.
final sesionProvider = StateProvider<bool>((ref) => false);

final usuarioProvider = Provider<Usuario>((ref) => usuarioDemo);

final alertasSismoProvider = StateProvider<bool>((ref) => true);
final agitarEmergenciaProvider = StateProvider<bool>((ref) => true);

class LugaresController extends StateNotifier<List<Lugar>> {
  LugaresController() : super(lugaresSemilla());

  Lugar? porId(String id) {
    for (final l in state) {
      if (l.id == id) return l;
    }
    return null;
  }

  void agregar(Lugar lugar) => state = [lugar, ...state];

  void actualizar(Lugar lugar) {
    state = [for (final l in state) if (l.id == lugar.id) lugar else l];
  }

  void actualizarPunto(String lugarId, Punto punto) {
    final lugar = porId(lugarId);
    if (lugar == null) return;
    actualizar(lugar.copyWith(puntos: [for (final p in lugar.puntos) if (p.n == punto.n) punto else p]));
  }

  void quitarPunto(String lugarId, int n) {
    final lugar = porId(lugarId);
    if (lugar == null) return;
    actualizar(lugar.copyWith(puntos: lugar.puntos.where((p) => p.n != n).toList()));
  }

  Punto agregarPunto(String lugarId) {
    final lugar = porId(lugarId);
    if (lugar == null) throw StateError('Lugar $lugarId no existe');
    final siguiente = (lugar.puntos.isEmpty ? 0 : lugar.puntos.map((p) => p.n).reduce((a, b) => a > b ? a : b)) + 1;
    final nuevo = Punto(
      n: siguiente,
      nombre: 'Punto nuevo $siguiente',
      validado: false,
      confianza: 'confírmalo tú',
      explicacion: 'Punto agregado manualmente. Revísalo en persona antes de confiar en él.',
      distanciaPuerta: '—',
      resistencia: Resistencia.media,
      riesgosCerca: 0,
      posicionPiso: const Offset(0, 0),
    );
    actualizar(lugar.copyWith(puntos: [...lugar.puntos, nuevo]));
    return nuevo;
  }
}

final lugaresProvider = StateNotifierProvider<LugaresController, List<Lugar>>((ref) => LugaresController());

/// Último lugar visto/escaneado — lo que el modo emergencia abre sin red,
/// sin GPS y sin sesión, desde el último modelo en caché.
final ultimoLugarIdProvider = StateProvider<String?>((ref) => null);

Lugar? buscarLugar(List<Lugar> lugares, String id) {
  for (final l in lugares) {
    if (l.id == id) return l;
  }
  return null;
}
