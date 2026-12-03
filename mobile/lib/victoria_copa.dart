import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/npc_elo_fuego.dart';
import 'package:brilliant_mobile/npc_elo_slime.dart';
import 'package:brilliant_mobile/npcs_elo_dulce.dart';
import 'package:brilliant_mobile/npcs_elo_helado.dart';
import 'package:brilliant_mobile/tema_mapa.dart' show NpcsElo;

/// Al ganar una partida, después de la animación del ELO, los personajes del
/// mapa entregan la copa de la victoria entre destellos: en el Reino Helado
/// la levantan juntos el rey de hielo y su pingüino; en el Reino del Fuego la
/// princesa de fuego la alza con una mano entre brasas. Aparece creciendo
/// poco a poco para no empujar de golpe lo de abajo.
class VictoriaConCopa extends StatefulWidget {
  const VictoriaConCopa({
    super.key,
    this.npcs = NpcsElo.reyYPinguino,
    this.espera = Duration.zero,
    this.empate = false,
  });

  /// Quién entrega la copa: los personajes del mapa.
  final NpcsElo npcs;

  /// Los personajes que sí tienen escena con la copa.
  static bool tieneCopa(NpcsElo npcs) => npcs != NpcsElo.monito;

  /// Cuánto esperar antes de salir (lo que dura la animación del ELO).
  final Duration espera;

  /// Si ganaron varios empatados: la copa se comparte.
  final bool empate;

  /// Cuánto tarda en crecer al aparecer.
  static const double segundosAparicion = 0.5;

  /// Cuánto dura el festejo con la copa, hasta quedarse quietos.
  static const double segundosFestejo = 3;

  /// Qué tanto se ve, de 0 (aún no sale) a 1 (completa), según los segundos
  /// que pasaron desde que se puso y los que debía esperar.
  static double aparicion(double tiempo, double espera) =>
      ((tiempo - espera) / segundosAparicion).clamp(0.0, 1.0);

  /// Cuánto sube la copa al levantarla, en píxeles (0 al terminar).
  static double alzada(double fiesta) {
    final queda = (1 - fiesta / segundosFestejo).clamp(0.0, 1.0);
    return math.sin(fiesta * 6).abs() * 5 * queda;
  }

  @override
  State<VictoriaConCopa> createState() => _VictoriaConCopaState();
}

class _VictoriaConCopaState extends State<VictoriaConCopa>
    with SingleTickerProviderStateMixin {
  late final Ticker _reloj = createTicker(_avanzar);
  Duration _anterior = Duration.zero;

  /// Segundos desde que se puso; sin animación, ya terminó todo.
  double _tiempo = 0;
  bool _empezo = false;

  double get _espera => widget.espera.inMilliseconds / 1000;
  double get _fin =>
      _espera +
      VictoriaConCopa.segundosAparicion +
      VictoriaConCopa.segundosFestejo;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final quieta =
        !Decoraciones.animadas ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (quieta) {
      // Sin animación sale directo, ya con la copa en alto.
      _tiempo = _fin;
      if (_reloj.isActive) _reloj.stop();
    } else if (!_empezo) {
      _empezo = true;
      _reloj.start();
    }
  }

  void _avanzar(Duration transcurrido) {
    final dt =
        (transcurrido - _anterior).inMicroseconds /
        Duration.microsecondsPerSecond;
    _anterior = transcurrido;
    setState(() => _tiempo += dt);
    if (_tiempo >= _fin) _reloj.stop();
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final aparicion = VictoriaConCopa.aparicion(_tiempo, _espera);
    final fuego = widget.npcs == NpcsElo.princesaFuego;
    final dulce = widget.npcs == NpcsElo.princesaYMentita;
    final slime = widget.npcs == NpcsElo.princesaSlime;
    final (reino, sufijo) = fuego
        ? ('Reino del Fuego', 'fuego')
        : dulce
        ? ('Reino Dulce', 'dulce')
        : slime
        ? ('Reino de Slime', 'slime')
        : ('Reino Helado', 'helado');
    if (aparicion == 0) {
      return SizedBox.shrink(key: Key('victoria-$sufijo-esperando'));
    }
    // Segundos de fiesta desde que empezó a salir.
    final fiesta = math.max(0.0, _tiempo - _espera);
    final crece = Curves.easeOutBack.transform(aparicion);

    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: Curves.easeOut.transform(aparicion),
        child: Transform.scale(
          scale: 0.6 + 0.4 * crece,
          child: Container(
            key: Key('victoria-$sufijo'),
            width: double.infinity,
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: fuego
                    ? const [Color(0xFFFFE1CC), Color(0xFFFFF3C4)]
                    : dulce
                    ? const [Color(0xFFFFE0F0), Color(0xFFFFF3C4)]
                    : slime
                    ? const [Color(0xFFEAF6C8), Color(0xFFFFF3C4)]
                    : const [Color(0xFFE6F4FF), Color(0xFFFFF3C4)],
              ),
              border: Border.all(color: const Color(0xFFE5B83B), width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (fuego)
                  _EscenaCopaFuego(fiesta: fiesta)
                else if (dulce)
                  _EscenaCopaDulce(fiesta: fiesta)
                else if (slime)
                  _EscenaCopaSlime(fiesta: fiesta)
                else
                  _EscenaCopa(fiesta: fiesta),
                const SizedBox(height: 6),
                const Text(
                  '¡Victoria!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF6B4E00),
                  ),
                ),
                Text(
                  widget.empate
                      ? 'Compartes la copa del $reino'
                      : 'La copa del $reino es tuya',
                  key: const Key('victoria-texto'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: fuego
                        ? const Color(0xFFB23A12)
                        : dulce
                        ? const Color(0xFFB3168A)
                        : slime
                        ? const Color(0xFF55741A)
                        : const Color(0xFF1F3FA8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// El rey a la izquierda y el pingüino a la derecha levantan juntos la copa:
/// la base descansa en la mano del rey y en la aleta del pingüino. Con
/// destellos alrededor.
class _EscenaCopa extends StatelessWidget {
  const _EscenaCopa({required this.fiesta});

  /// Segundos de festejo.
  final double fiesta;

  static const double ancho = 104;
  static const double alto = 88;

  @override
  Widget build(BuildContext context) {
    final duraFestejo = fiesta < VictoriaConCopa.segundosFestejo;
    final alzada = VictoriaConCopa.alzada(fiesta);
    // Los brincos se calman igual que la copa.
    double brinco(double fase) => duraFestejo
        ? NpcsEloHelado.alturaSalto(
            fiesta *
                NpcsEloHelado.duracionFestejo /
                VictoriaConCopa.segundosFestejo,
            fase,
          )
        : 0;

    return SizedBox(
      width: ancho,
      height: alto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              key: const Key('destellos-copa'),
              painter: PintorDestellos(tiempo: fiesta),
            ),
          ),
          // La copa en alto, sostenida por los dos.
          Positioned(
            // La base queda justo sobre la mano del rey y la aleta del pingüino.
            left: 42,
            top: 8.5 - alzada,
            child: const CustomPaint(
              key: Key('copa-victoria'),
              size: tamanoCopa,
              painter: PintorCopa(),
            ),
          ),
          Positioned(
            left: 2,
            bottom: brinco(0),
            child: CustomPaint(
              key: const Key('rey-hielo-copa'),
              size: tamanoReyHielo,
              painter: PintorReyHielo(
                feliz: true,
                meneo: duraFestejo ? NpcsEloHelado.meneo(fiesta, 0) * 0.5 : 0,
              ),
            ),
          ),
          Positioned(
            left: 70,
            bottom: brinco(1.3),
            child: CustomPaint(
              key: const Key('pinguino-copa'),
              size: tamanoPinguino,
              painter: PintorPinguino(
                feliz: true,
                aleteo: duraFestejo ? NpcsEloHelado.meneo(fiesta, 1.3) : 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// La princesa de fuego festeja con la copa en alto en la mano derecha y
/// saluda con la izquierda, entre brasas y destellos.
class _EscenaCopaFuego extends StatelessWidget {
  const _EscenaCopaFuego({required this.fiesta});

  /// Segundos de festejo.
  final double fiesta;

  static const double ancho = 96;
  static const double alto = 116;

  /// Dónde va ella dentro de la escena.
  static const double izquierda = 14;

  /// Qué tan grande va la copa respecto a sus medidas.
  static const double escalaCopa = 0.84;

  @override
  Widget build(BuildContext context) {
    final duraFestejo = fiesta < VictoriaConCopa.segundosFestejo;
    final alzada = VictoriaConCopa.alzada(fiesta);
    final brinco = duraFestejo
        ? NpcsEloHelado.alturaSalto(
            fiesta *
                NpcsEloHelado.duracionFestejo /
                VictoriaConCopa.segundosFestejo,
            0.6,
          )
        : 0.0;
    // La mano que sostiene la copa, ya en la escena.
    final mano = Offset(
      izquierda + PintorPrincesaFuego.manoDeLaCopa.dx / 100 * 52,
      PintorPrincesaFuego.manoDeLaCopa.dy / 194 * 101,
    );
    final copa = Size(36 * escalaCopa, 42 * escalaCopa);
    final arribaDeElla = alto - tamanoPrincesaFuego.height - brinco;

    return SizedBox(
      width: ancho,
      height: alto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              key: const Key('brasas-copa'),
              painter: PintorBrasasFestejo(tiempo: fiesta),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              key: const Key('destellos-copa'),
              painter: PintorDestellos(tiempo: fiesta),
            ),
          ),
          Positioned(
            left: izquierda,
            bottom: brinco,
            child: CustomPaint(
              key: const Key('princesa-fuego-copa'),
              size: tamanoPrincesaFuego,
              painter: PintorPrincesaFuego(
                feliz: true,
                copaEnAlto: true,
                meneo: duraFestejo ? NpcsEloHelado.meneo(fiesta, 0.6) : 0,
              ),
            ),
          ),
          // La copa en alto: su base descansa en la mano de ella.
          Positioned(
            left: mano.dx - copa.width / 2,
            top: arribaDeElla + mano.dy - copa.height + 5 - alzada,
            child: CustomPaint(
              key: const Key('copa-victoria'),
              size: copa,
              painter: const PintorCopa(),
            ),
          ),
        ],
      ),
    );
  }
}

/// La princesa de chicle a la izquierda y el mayordomo de menta a la derecha
/// levantan juntos la copa: ella con la mano derecha y él con la izquierda.
class _EscenaCopaDulce extends StatelessWidget {
  const _EscenaCopaDulce({required this.fiesta});

  /// Segundos de festejo.
  final double fiesta;

  static const double ancho = 104;
  static const double alto = 100;

  /// Dónde va cada uno dentro de la escena.
  static const double izquierdaElla = 4;
  static const double izquierdaEl = 56;

  /// Qué tan grande va la copa respecto a sus medidas.
  static const double escalaCopa = 0.84;

  @override
  Widget build(BuildContext context) {
    final duraFestejo = fiesta < VictoriaConCopa.segundosFestejo;
    final alzada = VictoriaConCopa.alzada(fiesta);
    final meneo = duraFestejo ? NpcsEloHelado.meneo(fiesta, 1.3) : 0.0;
    // Las manos que sostienen la copa, ya en la escena (sin brincar: así la
    // copa no se les escapa).
    final manoElla = Offset(
      izquierdaElla +
          PintorPrincesaDulce.manoDeLaCopa.dx / 100 * tamanoPrincesaDulce.width,
      alto -
          tamanoPrincesaDulce.height +
          PintorPrincesaDulce.manoDeLaCopa.dy /
              200 *
              tamanoPrincesaDulce.height,
    );
    final manoEl = Offset(
      izquierdaEl + PintorMentita.manoDeLaCopa.dx / 100 * tamanoMentita.width,
      alto -
          tamanoMentita.height +
          PintorMentita.manoDeLaCopa.dy / 140 * tamanoMentita.height,
    );
    final copa = Size(36 * escalaCopa, 42 * escalaCopa);
    // La base de la copa, entre las dos manos.
    final base = Offset(
      (manoElla.dx + manoEl.dx) / 2,
      math.min(manoElla.dy, manoEl.dy) + 3,
    );

    return SizedBox(
      width: ancho,
      height: alto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              key: const Key('destellos-copa'),
              painter: PintorDestellos(tiempo: fiesta),
            ),
          ),
          Positioned(
            left: izquierdaElla,
            bottom: 0,
            child: CustomPaint(
              key: const Key('princesa-dulce-copa'),
              size: tamanoPrincesaDulce,
              painter: const PintorPrincesaDulce(feliz: true, copaEnAlto: true),
            ),
          ),
          Positioned(
            left: izquierdaEl,
            bottom: 0,
            child: CustomPaint(
              key: const Key('mentita-copa'),
              size: tamanoMentita,
              painter: PintorMentita(
                feliz: true,
                copaEnAlto: true,
                meneo: meneo,
              ),
            ),
          ),
          Positioned(
            left: base.dx - copa.width / 2,
            top: base.dy - copa.height - alzada,
            child: CustomPaint(
              key: const Key('copa-victoria'),
              size: copa,
              painter: const PintorCopa(),
            ),
          ),
        ],
      ),
    );
  }
}

/// La princesa de slime festeja con la copa en alto en su bracito derecho y
/// saluda con el otro, entre destellos.
class _EscenaCopaSlime extends StatelessWidget {
  const _EscenaCopaSlime({required this.fiesta});

  /// Segundos de festejo.
  final double fiesta;

  static const double ancho = 96;
  static const double alto = 100;

  /// Dónde va ella dentro de la escena.
  static const double izquierda = 14;

  /// Qué tan grande va la copa respecto a sus medidas.
  static const double escalaCopa = 0.84;

  @override
  Widget build(BuildContext context) {
    final duraFestejo = fiesta < VictoriaConCopa.segundosFestejo;
    final alzada = VictoriaConCopa.alzada(fiesta);
    final brinco = duraFestejo
        ? NpcsEloHelado.alturaSalto(
            fiesta *
                NpcsEloHelado.duracionFestejo /
                VictoriaConCopa.segundosFestejo,
            0.4,
          )
        : 0.0;
    // La punta del bracito que sostiene la copa, ya en la escena.
    final mano = Offset(
      izquierda +
          PintorPrincesaSlime.manoDeLaCopa.dx / 100 * tamanoPrincesaSlime.width,
      PintorPrincesaSlime.manoDeLaCopa.dy / 125 * tamanoPrincesaSlime.height,
    );
    final copa = Size(36 * escalaCopa, 42 * escalaCopa);
    final arribaDeElla = alto - tamanoPrincesaSlime.height - brinco;

    return SizedBox(
      width: ancho,
      height: alto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              key: const Key('destellos-copa'),
              painter: PintorDestellos(tiempo: fiesta),
            ),
          ),
          Positioned(
            left: izquierda,
            bottom: brinco,
            child: CustomPaint(
              key: const Key('princesa-slime-copa'),
              size: tamanoPrincesaSlime,
              painter: PintorPrincesaSlime(
                feliz: true,
                copaEnAlto: true,
                meneo: duraFestejo ? NpcsEloHelado.meneo(fiesta, 0.4) : 0,
              ),
            ),
          ),
          // La copa en alto: su base descansa en la punta del bracito.
          Positioned(
            left: mano.dx - copa.width / 2,
            top: arribaDeElla + mano.dy - copa.height + 4 - alzada,
            child: CustomPaint(
              key: const Key('copa-victoria'),
              size: copa,
              painter: const PintorCopa(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Medidas en las que se dibuja la copa.
const Size tamanoCopa = Size(36, 42);

/// Una copa dorada de campeón: copa honda con dos asas, una estrella al
/// frente, su tallo y una base de dos escalones.
class PintorCopa extends CustomPainter {
  const PintorCopa();

  static const Color oro = Color(0xFFF5C330);
  static const Color oroClaro = Color(0xFFFFF1A8);
  static const Color oroOscuro = Color(0xFFC98E12);
  static const Color contorno = Color(0xFF1B1B1B);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / tamanoCopa.width, size.height / tamanoCopa.height);
    final linea = Paint()
      ..color = contorno
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;

    // Las asas: un trazo negro grueso con el oro encima.
    for (final lado in [-1.0, 1.0]) {
      final asa = Path()
        ..moveTo(18 + lado * 11, 6)
        ..cubicTo(18 + lado * 19, 6, 18 + lado * 18, 19, 18 + lado * 8, 21);
      canvas
        ..drawPath(
          asa,
          Paint()
            ..color = contorno
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4.2
            ..strokeCap = StrokeCap.round,
        )
        ..drawPath(
          asa,
          Paint()
            ..color = oro
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
    }

    // La copa honda.
    final copa = Path()
      ..moveTo(6, 3)
      ..lineTo(30, 3)
      ..cubicTo(30, 18, 26, 25, 18, 26)
      ..cubicTo(10, 25, 6, 18, 6, 3)
      ..close();
    canvas
      ..drawPath(
        copa,
        Paint()
          ..shader = const LinearGradient(
            colors: [oroClaro, oro, oroOscuro],
            stops: [0, 0.45, 1],
          ).createShader(const Rect.fromLTWH(6, 3, 24, 23)),
      )
      ..drawPath(copa, linea)
      // El borde de arriba.
      ..drawOval(
        const Rect.fromLTWH(6, 1.5, 24, 3.5),
        Paint()..color = oroOscuro,
      )
      ..drawOval(const Rect.fromLTWH(6, 1.5, 24, 3.5), linea);

    // La estrella del frente.
    final estrella = Path();
    for (var i = 0; i < 10; i++) {
      final radio = i.isEven ? 4.6 : 2.0;
      final angulo = -math.pi / 2 + i * math.pi / 5;
      final punto =
          const Offset(18, 13.5) +
          Offset(math.cos(angulo), math.sin(angulo)) * radio;
      i == 0
          ? estrella.moveTo(punto.dx, punto.dy)
          : estrella.lineTo(punto.dx, punto.dy);
    }
    estrella.close();
    canvas
      ..drawPath(estrella, Paint()..color = Colors.white)
      ..drawPath(
        estrella,
        Paint()
          ..color = oroOscuro
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );

    // Un brillo en la copa.
    canvas.drawLine(
      const Offset(10, 7),
      const Offset(11, 16),
      Paint()
        ..color = const Color(0xCCFFFFFF)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );

    // El tallo y la base de dos escalones.
    for (final (rect, color) in [
      (const Rect.fromLTRB(15.5, 25.5, 20.5, 32), oro),
      (const Rect.fromLTRB(10, 32, 26, 36.5), oroOscuro),
      (const Rect.fromLTRB(7, 36.5, 29, 41.5), oro),
    ]) {
      final pieza = RRect.fromRectAndRadius(rect, const Radius.circular(1.5));
      canvas
        ..drawRRect(pieza, Paint()..color = color)
        ..drawRRect(pieza, linea);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorCopa anterior) => false;
}

/// Destellitos de cuatro puntas que titilan alrededor de la copa.
class PintorDestellos extends CustomPainter {
  const PintorDestellos({required this.tiempo});

  final double tiempo;

  /// Dónde va cada destello, en fracción del ancho y del alto.
  static const List<Offset> lugares = [
    Offset(0.3, 0.08),
    Offset(0.74, 0.04),
    Offset(0.22, 0.34),
    Offset(0.82, 0.3),
    Offset(0.5, -0.06),
    Offset(0.62, 0.5),
  ];

  /// Qué tan grande se ve el destello [indice] (de 0.3 a 1), titilando.
  static double tamano(double tiempo, int indice) =>
      0.65 + 0.35 * math.sin(tiempo * 6 + indice * 1.7);

  @override
  void paint(Canvas canvas, Size size) {
    final pintura = Paint()..color = const Color(0xFFFFD54F);
    for (var i = 0; i < lugares.length; i++) {
      final centro = Offset(
        lugares[i].dx * size.width,
        lugares[i].dy * size.height,
      );
      final r = 4.5 * tamano(tiempo, i);
      final destello = Path()
        ..moveTo(centro.dx, centro.dy - r)
        ..quadraticBezierTo(centro.dx, centro.dy, centro.dx + r, centro.dy)
        ..quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy + r)
        ..quadraticBezierTo(centro.dx, centro.dy, centro.dx - r, centro.dy)
        ..quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy - r)
        ..close();
      canvas.drawPath(destello, pintura);
    }
  }

  @override
  bool shouldRepaint(PintorDestellos anterior) => anterior.tiempo != tiempo;
}
