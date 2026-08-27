import 'dart:ui';

import '../models/lugar.dart';

const demoCorreo = 's.reyesc2@uniandes.edu.co';
const demoClave = '1234';

const usuarioDemo = Usuario(
  nombre: 'Santiago Reyes',
  correo: demoCorreo,
  ciudad: 'Bogotá D.C.',
  tipoSangre: 'A+',
  contactos: [
    ContactoEmergencia(nombre: 'Camilo', relacion: 'Hermano', telefono: '310 555'),
  ],
);

/// Los 4 puntos de "Sala del apartamento" — copy exacto del prototipo.
/// Se reutiliza como resultado de cualquier escaneo nuevo simulado, ya que
/// es el único contenido de puntos detallado en el handoff.
List<Punto> puntosSalaApartamento() => [
      Punto(
        n: 1,
        nombre: 'Junto a la mesa de comedor',
        validado: true,
        confianza: 'confianza alta',
        explicacion:
            'Agáchate en el piso pegado a la pata gruesa de la mesa, del lado que da a '
            'la cocina. La madera maciza sostiene la carga y deja un hueco a su costado.',
        distanciaPuerta: '2,1 m',
        resistencia: Resistencia.alta,
        riesgosCerca: 1,
        posicionPiso: const Offset(44, -60),
      ),
      Punto(
        n: 2,
        nombre: 'Costado del sofá',
        validado: true,
        confianza: 'confianza alta',
        explicacion:
            'Agáchate pegado al costado largo del sofá, del lado contrario a la ventana. '
            'El armazón es de madera maciza: si el techo cede, deja un espacio libre a su lado.',
        distanciaPuerta: '1,4 m',
        resistencia: Resistencia.alta,
        riesgosCerca: 2,
        posicionPiso: const Offset(-70, 26),
      ),
      Punto(
        n: 3,
        nombre: 'Esquina del clóset',
        validado: false,
        confianza: 'confírmalo tú',
        explicacion:
            'El modelo cree que el clóset empotrado resiste, pero no pudo ver su anclaje '
            'al muro. Revísalo y confirma el punto si está fijo.',
        distanciaPuerta: '3,4 m',
        resistencia: Resistencia.media,
        riesgosCerca: 0,
        posicionPiso: const Offset(72, 22),
      ),
      Punto(
        n: 4,
        nombre: 'Lado del escritorio',
        validado: false,
        confianza: 'confírmalo tú',
        explicacion:
            'Hay espacio libre junto al escritorio, pero la lámpara de pie de al lado '
            'puede caer encima. Muévela y este punto sube a validado.',
        distanciaPuerta: '4,0 m',
        resistencia: Resistencia.media,
        riesgosCerca: 1,
        posicionPiso: const Offset(18, 108),
      ),
    ];

List<Punto> _puntosGenericos(int n, {required bool primeroSugerido}) {
  return List.generate(n, (i) {
    final validado = !(primeroSugerido && i == 0);
    return Punto(
      n: i + 1,
      nombre: 'Punto seguro ${i + 1}',
      validado: validado,
      confianza: validado ? 'confianza alta' : 'confírmalo tú',
      explicacion: validado
          ? 'Espacio libre junto a un mueble macizo, lejos de lo que puede caer.'
          : 'El modelo no pudo confirmar el anclaje de este mueble. Revísalo en persona.',
      distanciaPuerta: '${(1.5 + i * 0.8).toStringAsFixed(1)} m',
      resistencia: validado ? Resistencia.alta : Resistencia.media,
      riesgosCerca: validado ? 1 : 0,
      posicionPiso: Offset(-40.0 + i * 60, -30.0 + i * 40),
    );
  });
}

List<Lugar> lugaresSemilla() => [
      Lugar(
        id: 'sala-apartamento',
        nombre: 'Sala del apartamento',
        categoria: Categoria.hogar,
        escaneadoEn: DateTime.now().subtract(const Duration(days: 3)),
        areaM2: 18,
        objetosDetectados: 7,
        duracionEscaneo: const Duration(seconds: 42),
        rutaMalla: 'malla/sala-apartamento.mesh',
        puntos: puntosSalaApartamento(),
      ),
      Lugar(
        id: 'oficina-piso-8',
        nombre: 'Oficina piso 8',
        categoria: Categoria.trabajo,
        escaneadoEn: DateTime.now().subtract(const Duration(days: 14)),
        areaM2: 22,
        objetosDetectados: 9,
        duracionEscaneo: const Duration(seconds: 51),
        rutaMalla: 'malla/oficina-piso-8.mesh',
        puntos: _puntosGenericos(2, primeroSugerido: false),
      ),
      Lugar(
        id: 'cuarto-sofia',
        nombre: 'Cuarto de Sofía',
        categoria: Categoria.estudio,
        escaneadoEn: DateTime.now().subtract(const Duration(days: 1)),
        areaM2: 12,
        objetosDetectados: 5,
        duracionEscaneo: const Duration(seconds: 36),
        rutaMalla: 'malla/cuarto-sofia.mesh',
        puntos: _puntosGenericos(1, primeroSugerido: true),
      ),
    ];
