import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class EscaneoState {
  const EscaneoState({this.progreso = 0, this.pausado = false, this.completo = false});

  final int progreso;
  final bool pausado;
  final bool completo;

  EscaneoState copyWith({int? progreso, bool? pausado, bool? completo}) {
    return EscaneoState(
      progreso: progreso ?? this.progreso,
      pausado: pausado ?? this.pausado,
      completo: completo ?? this.completo,
    );
  }
}

/// Progreso +2% cada 110 ms (~5.5 s), pausable con "Pausar", o terminado de
/// golpe al 100% con el botón de stop.
class EscaneoController extends StateNotifier<EscaneoState> {
  EscaneoController() : super(const EscaneoState()) {
    _tick();
  }

  Timer? _timer;

  void _tick() {
    _timer = Timer.periodic(const Duration(milliseconds: 110), (t) {
      if (state.pausado || state.completo) return;
      final siguiente = state.progreso + 2;
      if (siguiente >= 100) {
        state = state.copyWith(progreso: 100, completo: true);
        t.cancel();
      } else {
        state = state.copyWith(progreso: siguiente);
      }
    });
  }

  void alternarPausa() => state = state.copyWith(pausado: !state.pausado);

  void terminarAhora() {
    _timer?.cancel();
    state = state.copyWith(progreso: 100, completo: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final escaneoControllerProvider = StateNotifierProvider.autoDispose<EscaneoController, EscaneoState>(
  (ref) => EscaneoController(),
);

class ProcesandoController extends StateNotifier<int> {
  ProcesandoController() : super(0) {
    _timer = Timer.periodic(const Duration(milliseconds: 90), (t) {
      final siguiente = state + 2;
      if (siguiente >= 100) {
        state = 100;
        t.cancel();
      } else {
        state = siguiente;
      }
    });
  }

  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Progreso +2% cada 90 ms (~4.5 s).
final procesandoControllerProvider = StateNotifierProvider.autoDispose<ProcesandoController, int>(
  (ref) => ProcesandoController(),
);
