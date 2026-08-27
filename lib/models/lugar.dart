import 'dart:ui';

enum Categoria { hogar, trabajo, estudio }

extension CategoriaLabel on Categoria {
  String get label => switch (this) {
        Categoria.hogar => 'Hogar',
        Categoria.trabajo => 'Trabajo',
        Categoria.estudio => 'Estudio',
      };
}

enum Resistencia { alta, media, baja }

extension ResistenciaLabel on Resistencia {
  String get label => switch (this) {
        Resistencia.alta => 'Alta',
        Resistencia.media => 'Media',
        Resistencia.baja => 'Baja',
      };
}

class Punto {
  Punto({
    required this.n,
    required this.nombre,
    required this.validado,
    required this.confianza,
    required this.explicacion,
    required this.distanciaPuerta,
    required this.resistencia,
    required this.riesgosCerca,
    required this.posicionPiso,
  });

  final int n;
  final String nombre;
  final bool validado;
  final String confianza;
  final String explicacion;
  final String distanciaPuerta;
  final Resistencia resistencia;
  final int riesgosCerca;
  final Offset posicionPiso;

  Punto copyWith({
    int? n,
    String? nombre,
    bool? validado,
    String? confianza,
    String? explicacion,
    String? distanciaPuerta,
    Resistencia? resistencia,
    int? riesgosCerca,
    Offset? posicionPiso,
  }) {
    return Punto(
      n: n ?? this.n,
      nombre: nombre ?? this.nombre,
      validado: validado ?? this.validado,
      confianza: confianza ?? this.confianza,
      explicacion: explicacion ?? this.explicacion,
      distanciaPuerta: distanciaPuerta ?? this.distanciaPuerta,
      resistencia: resistencia ?? this.resistencia,
      riesgosCerca: riesgosCerca ?? this.riesgosCerca,
      posicionPiso: posicionPiso ?? this.posicionPiso,
    );
  }
}

class Lugar {
  Lugar({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.escaneadoEn,
    required this.areaM2,
    required this.objetosDetectados,
    required this.duracionEscaneo,
    required this.rutaMalla,
    required this.puntos,
  });

  final String id;
  final String nombre;
  final Categoria categoria;
  final DateTime escaneadoEn;
  final double areaM2;
  final int objetosDetectados;
  final Duration duracionEscaneo;
  final String rutaMalla;
  final List<Punto> puntos;

  int get puntosValidados => puntos.where((p) => p.validado).length;
  int get puntosSugeridos => puntos.where((p) => !p.validado).length;

  Lugar copyWith({
    String? id,
    String? nombre,
    Categoria? categoria,
    DateTime? escaneadoEn,
    double? areaM2,
    int? objetosDetectados,
    Duration? duracionEscaneo,
    String? rutaMalla,
    List<Punto>? puntos,
  }) {
    return Lugar(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      categoria: categoria ?? this.categoria,
      escaneadoEn: escaneadoEn ?? this.escaneadoEn,
      areaM2: areaM2 ?? this.areaM2,
      objetosDetectados: objetosDetectados ?? this.objetosDetectados,
      duracionEscaneo: duracionEscaneo ?? this.duracionEscaneo,
      rutaMalla: rutaMalla ?? this.rutaMalla,
      puntos: puntos ?? this.puntos,
    );
  }
}

class ContactoEmergencia {
  const ContactoEmergencia({required this.nombre, required this.relacion, required this.telefono});

  final String nombre;
  final String relacion;
  final String telefono;
}

class Usuario {
  const Usuario({
    required this.nombre,
    required this.correo,
    required this.ciudad,
    required this.tipoSangre,
    required this.contactos,
  });

  final String nombre;
  final String correo;
  final String ciudad;
  final String tipoSangre;
  final List<ContactoEmergencia> contactos;

  String get iniciales {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    if (partes.length == 1) return partes.first.substring(0, 1).toUpperCase();
    return (partes.first.substring(0, 1) + partes.last.substring(0, 1)).toUpperCase();
  }
}
