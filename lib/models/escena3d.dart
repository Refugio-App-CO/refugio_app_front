/// Geometría fija de la escena 3D de "Sala del apartamento" — la única
/// descrita con medidas exactas en el handoff. Se reutiliza como render de
/// cualquier lugar hasta que el escaneo real (ARKit/ARCore) genere geometría
/// propia por lugar.
library;

/// Una caja con forma de prisma rectangular en el espacio del piso.
/// `cx`,`cy` = centro en el plano del piso · `z0` = elevación de la base ·
/// `w`,`d`,`h` = ancho, profundidad y alto.
class CajaMueble {
  const CajaMueble({required this.cx, required this.cy, required this.z0, required this.w, required this.d, required this.h});

  final double cx, cy, z0, w, d, h;
}

class Mueble {
  const Mueble({required this.id, required this.nombre, required this.riesgo, required this.cajas, required this.etiquetaX, required this.etiquetaY});

  final String id;
  final String nombre;
  final bool riesgo;
  final List<CajaMueble> cajas;
  final double etiquetaX, etiquetaY;

  double get alturaMax => cajas.map((c) => c.z0 + c.h).reduce((a, b) => a > b ? a : b);
}

List<CajaMueble> _patas({required double cx, required double cy, required double w, required double d, required double lado, required double h}) {
  final hw = w / 2 - lado / 2;
  final hd = d / 2 - lado / 2;
  return [
    CajaMueble(cx: cx - hw, cy: cy - hd, z0: 0, w: lado, d: lado, h: h),
    CajaMueble(cx: cx + hw, cy: cy - hd, z0: 0, w: lado, d: lado, h: h),
    CajaMueble(cx: cx - hw, cy: cy + hd, z0: 0, w: lado, d: lado, h: h),
    CajaMueble(cx: cx + hw, cy: cy + hd, z0: 0, w: lado, d: lado, h: h),
  ];
}

final List<Mueble> mueblesSala = [
  Mueble(
    id: 'mesa',
    nombre: 'Mesa de comedor',
    riesgo: false,
    etiquetaX: -50,
    etiquetaY: -60,
    cajas: [
      const CajaMueble(cx: -50, cy: -60, z0: 66, w: 140, d: 84, h: 8),
      ..._patas(cx: -50, cy: -60, w: 140, d: 84, lado: 9, h: 66),
    ],
  ),
  const Mueble(
    id: 'sofa',
    nombre: 'Sofá',
    riesgo: false,
    etiquetaX: -152,
    etiquetaY: 132,
    cajas: [
      CajaMueble(cx: -70, cy: 85, z0: 12, w: 150, d: 56, h: 30),
      CajaMueble(cx: -70, cy: 120, z0: 0, w: 150, d: 14, h: 68),
      CajaMueble(cx: -138, cy: 92, z0: 6, w: 14, d: 70, h: 44),
      CajaMueble(cx: -2, cy: 92, z0: 6, w: 14, d: 70, h: 44),
    ],
  ),
  const Mueble(
    id: 'closet',
    nombre: 'Clóset',
    riesgo: false,
    etiquetaX: 132,
    etiquetaY: -20,
    cajas: [
      CajaMueble(cx: 122, cy: -60, z0: 0, w: 68, d: 130, h: 184),
    ],
  ),
  Mueble(
    id: 'escritorio',
    nombre: 'Escritorio',
    riesgo: false,
    etiquetaX: 132,
    etiquetaY: 118,
    cajas: [
      const CajaMueble(cx: 100, cy: 100, z0: 64, w: 100, d: 54, h: 8),
      ..._patas(cx: 100, cy: 100, w: 100, d: 54, lado: 8, h: 64),
    ],
  ),
  const Mueble(
    id: 'biblioteca',
    nombre: 'Biblioteca',
    riesgo: true,
    etiquetaX: -14,
    etiquetaY: -126,
    cajas: [
      CajaMueble(cx: 20, cy: -126, z0: 0, w: 100, d: 28, h: 168),
      CajaMueble(cx: 20, cy: -126, z0: 56, w: 96, d: 26, h: 4),
      CajaMueble(cx: 20, cy: -126, z0: 112, w: 96, d: 26, h: 4),
    ],
  ),
];

/// Piso 320×280 centrado en el origen.
const double pisoAncho = 320;
const double pisoProfundo = 280;

/// Pared del fondo 320×210 y pared izquierda 280×210.
const double paredAlto = 210;
