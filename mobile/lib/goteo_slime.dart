import 'dart:math' as math;

/// Una gota de slime que ya se soltó y va cayendo.
class GotaCayendo {
  GotaCayendo({required this.y});

  /// Qué tan abajo va, de 0 (arriba) a 1 (abajo).
  double y;

  /// Cuánto del alto baja por segundo; va acelerando.
  double velocidad = 0;
}

/// Un hilo de slime que cuelga desde arriba y se va estirando. Cuando llega a
/// su largo, la gota de la punta se suelta y cae, y el hilo vuelve a empezar.
/// Las medidas van de 0 a 1 (fracción del ancho y del alto).
class HiloSlime {
  HiloSlime({
    required this.x,
    required this.largoMaximo,
    required this.velocidad,
    required this.grosor,
    this.largo = 0,
  });

  /// De dónde cuelga, de 0 (izquierda) a 1 (derecha).
  final double x;

  /// Hasta dónde se estira antes de soltar la gota.
  double largoMaximo;

  /// Cuánto del alto se estira por segundo.
  final double velocidad;

  /// Qué tan gordo es, en píxeles.
  final double grosor;

  /// Cuánto lleva estirado.
  double largo;

  /// La gota que soltó y va cayendo; null si no hay ninguna.
  GotaCayendo? gota;

  /// Qué tan estirado está, de 0 a 1: la gota de la punta crece con esto.
  double get estirado => (largo / largoMaximo).clamp(0.0, 1.0);
}

/// El slime que cuelga y gotea detrás del tablero del Reino de Slime.
class GoteoSlime {
  GoteoSlime({this.cantidad = 9, int semilla = 6})
    : _azar = math.Random(semilla) {
    hilos = [
      for (var i = 0; i < cantidad; i++)
        HiloSlime(
          // Repartidos a lo ancho, con un poquito de desorden.
          x: ((i + 0.5) / cantidad + (_azar.nextDouble() - 0.5) * 0.06).clamp(
            0.02,
            0.98,
          ),
          largoMaximo: _nuevoLargo(),
          velocidad:
              velocidadMinima +
              _azar.nextDouble() * (velocidadMaxima - velocidadMinima),
          grosor:
              grosorMinimo + _azar.nextDouble() * (grosorMaximo - grosorMinimo),
          // Cada uno empieza a medio estirar, para que no goteen todos juntos.
          largo: _azar.nextDouble() * largoMinimo,
        ),
    ];
  }

  static const double largoMinimo = 0.06;
  static const double largoMaximo = 0.2;
  static const double velocidadMinima = 0.012;
  static const double velocidadMaxima = 0.03;
  static const double grosorMinimo = 3;
  static const double grosorMaximo = 6;

  /// Fracción del alto por segundo al cuadrado con que acelera al caer.
  static const double gravedad = 0.9;

  /// Una gota que pasó de aquí ya salió de la vista.
  static const double abajo = 1.05;

  final int cantidad;
  final math.Random _azar;
  late final List<HiloSlime> hilos;

  double _nuevoLargo() =>
      largoMinimo + _azar.nextDouble() * (largoMaximo - largoMinimo);

  /// Avanza [segundos]. Un tiempo negativo no hace nada; uno grande se
  /// limita para que no salten de golpe.
  void avanzar(double segundos) {
    if (segundos <= 0) return;
    final dt = math.min(segundos, 0.1);
    for (final hilo in hilos) {
      if (hilo.gota case final gota?) {
        gota
          ..velocidad += gravedad * dt
          ..y += gota.velocidad * dt;
        if (gota.y > abajo) hilo.gota = null;
      }
      hilo.largo += hilo.velocidad * dt;
      if (hilo.largo >= hilo.largoMaximo) {
        // Se suelta la gota y el hilo vuelve a empezar, con otro largo.
        hilo
          ..gota = GotaCayendo(y: hilo.largoMaximo)
          ..largo = 0
          ..largoMaximo = _nuevoLargo();
      }
    }
  }
}
