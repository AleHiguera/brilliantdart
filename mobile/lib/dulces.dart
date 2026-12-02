import 'dart:math' as math;

/// Los tipos de dulcecito que caen en el Reino Dulce.
enum TipoDulce {
  /// Un caramelo envuelto, con sus puntas torcidas.
  caramelo,

  /// Una paletita redonda con su palito.
  paleta,

  /// Una gragea alargada.
  gragea,
}

/// Un dulcecito que cae. Su posición va de 0 a 1 en cada eje (fracción del
/// ancho y del alto), así sirve para cualquier tamaño de pantalla.
class Dulce {
  Dulce({
    required this.x,
    required this.y,
    required this.tamano,
    required this.velocidad,
    required this.giro,
    required this.velocidadGiro,
    required this.tipo,
    required this.color,
  });

  /// Dónde cae, de 0 (izquierda) a 1 (derecha).
  double x;

  /// Qué tan abajo va, de 0 (arriba) a 1 (abajo).
  double y;

  /// Su tamaño en píxeles.
  final double tamano;

  /// Cuánto del alto baja por segundo.
  final double velocidad;

  /// Cuánto ha girado, en radianes.
  double giro;

  /// Radianes por segundo que gira (negativo: al otro lado).
  final double velocidadGiro;

  TipoDulce tipo;

  /// Cuál de [Dulces.colores] lleva.
  int color;
}

/// Los dulcecitos que caen girando detrás del tablero del Reino Dulce. Al
/// salir por abajo vuelven a caer desde arriba, de otro tipo y color.
class Dulces {
  Dulces({this.cantidad = 18, int semilla = 8}) : _azar = math.Random(semilla) {
    dulces = [
      for (var i = 0; i < cantidad; i++)
        Dulce(
          x: _azar.nextDouble(),
          // Repartidos por toda la pantalla desde el principio.
          y: _azar.nextDouble(),
          tamano:
              tamanoMinimo + _azar.nextDouble() * (tamanoMaximo - tamanoMinimo),
          velocidad:
              velocidadMinima +
              _azar.nextDouble() * (velocidadMaxima - velocidadMinima),
          giro: _azar.nextDouble() * 2 * math.pi,
          velocidadGiro: (_azar.nextDouble() * 2 - 1) * 1.6,
          // Uno de cada tipo, por turnos, para que se vean todos.
          tipo: TipoDulce.values[i % TipoDulce.values.length],
          color: i % colores.length,
        ),
    ];
  }

  /// Los colores pastel de los dulces: rosa, menta, amarillo, lila y celeste.
  static const List<int> colores = [
    0xFFFF8CC6,
    0xFF7FE0C2,
    0xFFFFDB6E,
    0xFFC9A7F5,
    0xFF8ED3F5,
  ];

  static const double tamanoMinimo = 6;
  static const double tamanoMaximo = 11;
  static const double velocidadMinima = 0.025;
  static const double velocidadMaxima = 0.06;

  /// Desde dónde vuelve a caer un dulce (un poquito arriba de la pantalla).
  static const double arriba = -0.05;

  /// Hasta dónde baja antes de volver arriba (un poquito debajo).
  static const double abajo = 1.05;

  final int cantidad;
  final math.Random _azar;
  late final List<Dulce> dulces;

  /// Avanza [segundos]. Un tiempo negativo no hace nada; uno grande se
  /// limita para que no salten de golpe.
  void avanzar(double segundos) {
    if (segundos <= 0) return;
    final dt = math.min(segundos, 0.1);
    for (final dulce in dulces) {
      dulce
        ..y += dulce.velocidad * dt
        ..giro += dulce.velocidadGiro * dt;
      if (dulce.y > abajo) {
        dulce
          ..y = arriba
          ..x = _azar.nextDouble()
          ..tipo = TipoDulce.values[_azar.nextInt(TipoDulce.values.length)]
          ..color = _azar.nextInt(colores.length);
      }
    }
  }
}
