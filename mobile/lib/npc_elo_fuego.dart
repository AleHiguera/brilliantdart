import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:brilliant_mobile/celebracion_elo.dart' show PintorNubeTriste;
import 'package:brilliant_mobile/npcs_elo_helado.dart'
    show GloboDaIgual, NpcsEloHelado;
import 'package:brilliant_mobile/pintores_npc.dart' show ColoresNpc;

/// Colores de la princesa de fuego, sacados de su dibujo.
abstract final class ColoresNpcFuego {
  static const Color piel = Color(0xFFFFB81C);
  static const Color pielClara = Color(0xFFFFD04A);
  static const Color pielSombra = Color(0xFFF28A12);
  static const Color llama = Color(0xFFFF5A14);
  static const Color llamaClara = Color(0xFFFF8A3D);
  static const Color llamaPunta = Color(0xFFFF3D0A);
  static const Color llamaApagada = Color(0xFFB4502C);
  static const Color llamaApagadaOscura = Color(0xFF8A3A22);
  static const Color vestido = Color(0xFFF05A28);
  static const Color vestidoClaro = Color(0xFFFF7A45);
  static const Color vestidoSombra = Color(0xFFD5441F);
  static const Color ribete = Color(0xFFE8364A);
  static const Color gema = Color(0xFFD0102C);
  static const Color brilloGema = Color(0xFFFF8A96);
  static const Color resplandor = Color(0xFFFFE27A);
  static const Color rasgos = Color(0xFF3A1A00);
}

/// Medidas en las que se dibuja (como su dibujo: alta y delgada).
const Size tamanoPrincesaFuego = Size(52, 101);

/// Se dibuja en un espacio de 100 × 194, como su dibujo original.
const double _anchoBase = 100;
const double _altoBase = 194;

Paint _relleno(Color color) => Paint()..color = color;

/// El borde brillante de fuego: amarillo claro, sin líneas negras.
final Paint _brillo = Paint()
  ..color = const Color(0xE6FFE27A)
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.5
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round;

/// Rellena [figura] y le pone su borde brillante.
void _figura(Canvas canvas, Path figura, Paint relleno) {
  canvas
    ..drawPath(figura, relleno)
    ..drawPath(figura, _brillo);
}

/// Una gema roja en forma de rombo con su brillito.
void _gema(Canvas canvas, Offset centro, double ancho, double alto) {
  final rombo = Path()
    ..moveTo(centro.dx, centro.dy - alto / 2)
    ..lineTo(centro.dx + ancho / 2, centro.dy)
    ..lineTo(centro.dx, centro.dy + alto / 2)
    ..lineTo(centro.dx - ancho / 2, centro.dy)
    ..close();
  canvas
    ..drawPath(rombo, _relleno(ColoresNpcFuego.gema))
    ..drawPath(
      rombo,
      Paint()
        ..color = ColoresNpcFuego.ribete
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawPath(
      Path()
        ..moveTo(centro.dx, centro.dy - alto * 0.32)
        ..lineTo(centro.dx + ancho * 0.22, centro.dy)
        ..lineTo(centro.dx, centro.dy + alto * 0.05)
        ..lineTo(centro.dx - ancho * 0.22, centro.dy)
        ..close(),
      _relleno(ColoresNpcFuego.brilloGema),
    );
}

/// Un brazo delgado que pasa por [codo] y se afina hasta la mano, con una
/// manita abierta.
void _brazoCurvo(
  Canvas canvas,
  Offset hombro,
  Offset codo,
  Offset mano,
  Paint piel,
) {
  // El contorno del brazo: un lado de ida y el otro de vuelta.
  Offset normal(Offset a, Offset b) {
    final d = b - a;
    return Offset(-d.dy, d.dx) / d.distance;
  }

  final n1 = normal(hombro, codo);
  final n2 = normal(codo, mano);
  final nCodo = (n1 + n2) / 2;
  const grueso = 2.8;
  const medio = 2.1;
  const fino = 1.5;
  final brazo = Path()
    ..moveTo(hombro.dx + n1.dx * grueso, hombro.dy + n1.dy * grueso)
    ..quadraticBezierTo(
      codo.dx + nCodo.dx * medio,
      codo.dy + nCodo.dy * medio,
      mano.dx + n2.dx * fino,
      mano.dy + n2.dy * fino,
    )
    ..lineTo(mano.dx - n2.dx * fino, mano.dy - n2.dy * fino)
    ..quadraticBezierTo(
      codo.dx - nCodo.dx * medio,
      codo.dy - nCodo.dy * medio,
      hombro.dx - n1.dx * grueso,
      hombro.dy - n1.dy * grueso,
    )
    ..close();
  _figura(canvas, brazo, piel);

  // La manita abierta, alargada en la dirección del antebrazo.
  final d = mano - codo;
  final adelante = d / d.distance;
  final punta = mano + adelante * 4.2;
  final manita = Path()
    ..moveTo(mano.dx + n2.dx * 1.9, mano.dy + n2.dy * 1.9)
    ..quadraticBezierTo(
      punta.dx + n2.dx * 2.2,
      punta.dy + n2.dy * 2.2,
      punta.dx,
      punta.dy,
    )
    ..quadraticBezierTo(
      punta.dx - n2.dx * 1.6,
      punta.dy - n2.dy * 1.6,
      mano.dx - n2.dx * 1.9,
      mano.dy - n2.dy * 1.9,
    )
    ..close();
  _figura(canvas, manita, piel);
}

/// La princesa de fuego, como en su dibujo: el pelo es una llama grande
/// (base ancha alrededor de la cabeza, bordes ondulados que se afinan hasta
/// una punta alta, lenguas que se desprenden y un núcleo más claro por
/// dentro), un mechón en punta junto a la cara, el flequillo que se riza
/// hacia afuera y una brasa suelta; cara redonda con una gema en la frente;
/// un brazo estirado hacia un lado y el otro bajando; corpiño de solapas en V
/// con su gema, una falda de dos paneles en punta y debajo otra recta hasta
/// el piso. Sin líneas negras: sus bordes brillan como el fuego. Feliz saluda
/// con la mano; triste su llama se apaga, baja los brazos y llora.
class PintorPrincesaFuego extends CustomPainter {
  const PintorPrincesaFuego({
    required this.feliz,
    this.meneo = 0,
    this.lagrima = 0,
    this.copaEnAlto = false,
    this.encogido = false,
  });

  final bool feliz;

  /// «Da igual»: se encoge de hombros con las manos abiertas hacia arriba y
  /// la boca recta (cuando el ELO no cambió). Su llama sigue encendida, pero
  /// sin el resplandor de festejo. Con esto [meneo] (0 a 1) es cuánto sube
  /// los hombros.
  final bool encogido;

  /// Su llama está viva: contenta o «da igual»; solo triste se apaga.
  bool get _encendida => feliz || encogido;

  /// Levanta la copa de la victoria con la mano derecha (y saluda con la
  /// izquierda).
  final bool copaEnAlto;

  /// Dónde queda la mano que sostiene la copa, en el espacio de 100 × 194 en
  /// que se dibuja: ahí se apoya la base de la copa.
  static const Offset manoDeLaCopa = Offset(94, 58);

  /// De −1 a 1: cómo titila la llama y se mueve la mano que saluda.
  final double meneo;

  /// De 0 a 1: por dónde va bajando la lágrima cuando está triste.
  final double lagrima;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _anchoBase, size.height / _altoBase);

    final piel = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.1, -0.35),
        radius: 0.8,
        colors: [ColoresNpcFuego.pielClara, ColoresNpcFuego.piel],
      ).createShader(const Rect.fromLTWH(10, 40, 90, 90));

    // El resplandor del fuego alrededor, solo cuando está contenta.
    if (feliz) {
      const centro = Offset(55, 78);
      canvas.drawCircle(
        centro,
        80,
        Paint()
          ..shader = RadialGradient(
            colors: [
              ColoresNpcFuego.resplandor.withValues(alpha: 0.45),
              ColoresNpcFuego.resplandor.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: centro, radius: 80)),
      );
    }

    canvas
      ..save()
      ..translate(0, 4);
    _llama(canvas);
    canvas.restore();

    // Los brazos. Contenta, como en su dibujo: uno estirado hacia la
    // izquierda (saludando) y el otro bajando a la derecha. Triste, los dos
    // caídos junto al vestido.
    if (encogido) {
      // Encogida de hombros: codos abajo y las manos abiertas hacia arriba.
      final sube = meneo * 3;
      _brazoCurvo(
        canvas,
        const Offset(44, 89),
        const Offset(31, 100),
        Offset(25, 85 - sube),
        piel,
      );
      _brazoCurvo(
        canvas,
        const Offset(67, 91),
        const Offset(80, 101),
        Offset(87, 86 - sube),
        piel,
      );
    } else if (feliz) {
      final saludo = meneo * 4;
      _brazoCurvo(
        canvas,
        const Offset(44, 89),
        Offset(24, 90 + saludo * 0.3),
        Offset(5, 87 + saludo),
        piel,
      );
      if (copaEnAlto) {
        // El brazo derecho, arriba, con la copa.
        _brazoCurvo(
          canvas,
          const Offset(67, 91),
          const Offset(82, 78),
          manoDeLaCopa,
          piel,
        );
      } else {
        _brazoCurvo(
          canvas,
          const Offset(67, 91),
          const Offset(82, 108),
          Offset(95, 124 - meneo),
          piel,
        );
      }
    } else {
      _brazoCurvo(
        canvas,
        const Offset(44, 89),
        const Offset(40, 106),
        const Offset(38, 124),
        piel,
      );
      _brazoCurvo(
        canvas,
        const Offset(67, 91),
        const Offset(71, 108),
        const Offset(73, 125),
        piel,
      );
    }

    // El cuello.
    _figura(
      canvas,
      Path()..addRRect(
        RRect.fromLTRBR(52.5, 70, 59.5, 87, const Radius.circular(3)),
      ),
      piel,
    );

    _vestido(canvas);
    canvas
      ..save()
      ..translate(0, 4);
    _cara(canvas, piel);
    canvas
      ..restore()
      ..restore();
  }

  /// Cuánto se encoge lo que está sobre la cabeza cuando la llama se apaga.
  double get _altoLlama => _encendida ? 1.0 : 0.62;

  /// La altura [valor] de la llama, encogida si está triste (la cabeza no se
  /// mueve: lo que encoge es lo de arriba).
  double _y(double valor) => 50 - (50 - valor) * _altoLlama;

  /// El pelo en forma de llama, por capas como un fuego de verdad: rojo
  /// afuera, naranja en medio y un núcleo claro; más dos lenguas que se
  /// desprenden a los lados y una brasa suelta. Se inclina hacia la izquierda
  /// y termina en una punta alta; las puntas titilan.
  void _llama(Canvas canvas) {
    final m = meneo * 2.4;
    double y(double valor) => _y(valor);

    // La capa de afuera: base ancha alrededor de la cabeza; se inclina hacia
    // la izquierda con bordes ondulados y se afina hasta la punta, arriba a
    // la izquierda, como una llama que sube.
    final afuera = Path()
      ..moveTo(66, 62)
      ..cubicTo(70, 52, 66, 44, 62, y(38))
      ..cubicTo(64, y(28), 60, y(20), 54, y(14))
      ..cubicTo(52 + m * 0.4, y(8), 47 + m * 0.7, y(4), 41 + m, y(0))
      // Un ganchito de fuego cerca de la punta.
      ..cubicTo(41 + m * 0.5, y(6), 37, y(9), 33 + m * 0.4, y(10))
      ..cubicTo(35, y(14), 33, y(18), 30, y(22))
      // Una onda que se abre hacia la izquierda.
      ..cubicTo(24 + m * 0.3, y(24), 21, y(30), 24, y(36))
      ..cubicTo(27, y(38), 26, 44, 27, 48)
      ..cubicTo(25, 55, 29, 62, 33, 68)
      // El mechón en punta que baja junto a la cara, a la izquierda.
      ..cubicTo(35, 71, 36, 74, 36, 79)
      ..cubicTo(40, 72, 43, 66, 45, 62)
      ..cubicTo(52, 66, 60, 67, 66, 62)
      ..close();
    canvas
      ..drawPath(
        afuera,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: _encendida
                ? const [ColoresNpcFuego.llama, ColoresNpcFuego.llamaPunta]
                : const [
                    ColoresNpcFuego.llamaApagada,
                    ColoresNpcFuego.llamaApagadaOscura,
                  ],
          ).createShader(const Rect.fromLTWH(20, 0, 55, 80)),
      )
      ..drawPath(afuera, _brillo);

    // La capa del medio: otra llama dentro, naranja, también inclinada.
    final medio = Path()
      ..moveTo(60, 58)
      ..cubicTo(63, 48, 58, y(36), 54, y(30))
      ..cubicTo(55, y(22), 50, y(14), 43 + m * 0.8, y(8))
      ..cubicTo(42, y(16), 36, y(22), 33, y(30))
      ..cubicTo(30, y(38), 32, 50, 38, 58)
      ..cubicTo(45, 62, 53, 62, 60, 58)
      ..close();
    canvas.drawPath(
      medio,
      _relleno(
        _encendida ? ColoresNpcFuego.llamaClara : const Color(0xFFC4623A),
      ),
    );

    // El núcleo: la parte más caliente, casi amarilla.
    if (_encendida) {
      final nucleo = Path()
        ..moveTo(54, 56)
        ..cubicTo(56, 48, 52, 40, 46 + m * 0.6, y(22))
        ..cubicTo(42, 34, 38, 44, 40, 52)
        ..cubicTo(44, 57, 50, 58, 54, 56)
        ..close();
      canvas.drawPath(nucleo, _relleno(const Color(0xFFFFB347)));
    }

    // La brasa suelta en forma de rombo, a la derecha de la llama.
    if (_encendida) {
      final brasa = Offset(60 - m * 0.3, y(14));
      _figura(
        canvas,
        Path()
          ..moveTo(brasa.dx, brasa.dy - 4.5)
          ..lineTo(brasa.dx + 2, brasa.dy)
          ..lineTo(brasa.dx, brasa.dy + 4.5)
          ..lineTo(brasa.dx - 2, brasa.dy)
          ..close(),
        _relleno(ColoresNpcFuego.llama),
      );
    }
  }

  /// El vestido: debajo una falda recta más oscura hasta el piso; encima dos
  /// paneles que terminan en punta (el de atrás hacia la derecha y el de
  /// enfrente cruzando hacia la izquierda); y el corpiño con solapas en V,
  /// ribete rosa rojizo y la gema del pecho.
  void _vestido(Canvas canvas) {
    final ribete = Paint()
      ..color = ColoresNpcFuego.ribete
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // La falda recta de abajo, que llega al piso.
    _figura(
      canvas,
      Path()
        ..moveTo(36, 146)
        ..lineTo(75, 146)
        ..lineTo(77, 194)
        ..lineTo(34, 194)
        ..close(),
      _relleno(ColoresNpcFuego.vestidoSombra),
    );

    // El vestido de encima, de una sola pieza: corpiño ajustado y una falda
    // que se abre en campana y termina en dos puntas.
    final vestido = Path()
      ..moveTo(42, 85)
      ..lineTo(56.5, 99)
      ..lineTo(69, 87)
      ..cubicTo(70, 95, 69, 102, 67, 108)
      // La falda baja a la derecha hasta su punta.
      ..cubicTo(76, 120, 86, 131, 93, 143)
      // El borde de abajo vuelve hacia el centro.
      ..cubicTo(86, 148, 80, 153, 75, 157)
      ..cubicTo(68, 156, 60, 157, 54, 160)
      ..cubicTo(45, 165, 35, 170, 26, 175)
      // Y sube por la izquierda hasta la cintura.
      ..cubicTo(33, 156, 40, 132, 44.5, 108)
      ..cubicTo(43, 100, 41, 92, 42, 85)
      ..close();
    _figura(
      canvas,
      vestido,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ColoresNpcFuego.vestido, ColoresNpcFuego.vestidoSombra],
        ).createShader(const Rect.fromLTWH(26, 85, 67, 90)),
    );

    // El panel de enfrente: cruza en diagonal desde la cintura, a la derecha,
    // hasta la punta de la izquierda; es más claro y lleva ribete.
    final panel = Path()
      ..moveTo(66, 108)
      ..cubicTo(60, 128, 52, 150, 40, 168)
      ..cubicTo(36, 170, 31, 173, 26, 175)
      ..cubicTo(33, 156, 40, 132, 44.5, 108)
      ..close();
    canvas
      ..drawPath(
        panel,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [ColoresNpcFuego.vestidoClaro, ColoresNpcFuego.vestido],
          ).createShader(const Rect.fromLTWH(26, 108, 40, 67)),
      )
      ..drawPath(
        Path()
          ..moveTo(68, 92)
          ..cubicTo(68, 98, 67, 103, 66, 108)
          ..cubicTo(60, 128, 52, 150, 40, 168)
          ..lineTo(26, 175),
        ribete,
      );

    // Las solapas anchas en V, con su ribete.
    for (final (hombroAfuera, hombroAdentro) in [
      (const Offset(42, 85), const Offset(49, 84.5)),
      (const Offset(69, 87), const Offset(62, 85.5)),
    ]) {
      final solapa = Path()
        ..moveTo(hombroAfuera.dx, hombroAfuera.dy)
        ..lineTo(hombroAdentro.dx, hombroAdentro.dy)
        ..lineTo(56.5, 94)
        ..lineTo(56.5, 99)
        ..close();
      canvas
        ..drawPath(solapa, _relleno(ColoresNpcFuego.vestidoClaro))
        ..drawPath(solapa, ribete);
    }
    _gema(canvas, const Offset(59, 92), 5.5, 6.5);
  }

  /// La cara redonda, el flequillo que se riza hacia afuera a la derecha, la
  /// gema de la frente, los ojitos, la boca y, si está triste, una lágrima.
  void _cara(Canvas canvas, Paint piel) {
    _figura(
      canvas,
      Path()..addOval(
        Rect.fromCenter(center: const Offset(56, 60), width: 22, height: 21),
      ),
      piel,
    );

    // El flequillo: cruza la frente y baja por la derecha rizándose afuera.
    final llama = _encendida
        ? ColoresNpcFuego.llama
        : ColoresNpcFuego.llamaApagada;
    _figura(
      canvas,
      Path()
        ..moveTo(45, 58)
        ..cubicTo(45, 46, 55, 43, 63, 46)
        ..cubicTo(70, 49, 72, 57, 71, 64)
        ..cubicTo(72, 68, 75, 71, 69, 75)
        ..cubicTo(68, 68, 66, 60, 61, 55)
        ..cubicTo(55, 52, 49, 54, 45, 58)
        ..close(),
      _relleno(llama),
    );
    _gema(canvas, const Offset(57, 51), 5.5, 7.5);

    // Los ojitos negros y la boquita.
    final rasgos = _relleno(ColoresNpcFuego.rasgos);
    final bajan = _encendida ? 0.0 : 1.0;
    canvas
      ..drawCircle(Offset(51.5, 60.5 + bajan), 1.4, rasgos)
      ..drawCircle(Offset(59.5, 60.5 + bajan), 1.4, rasgos);
    final boca = Path();
    if (encogido) {
      // Una boca recta, un poquito chueca: «ni modo».
      boca
        ..moveTo(53, 65.6)
        ..lineTo(58.2, 65);
    } else if (feliz) {
      boca
        ..moveTo(53, 64.5)
        ..quadraticBezierTo(55.6, 67, 58.2, 64.5);
    } else {
      boca
        ..moveTo(53, 67)
        ..quadraticBezierTo(55.6, 65, 58.2, 67);
    }
    canvas.drawPath(
      boca,
      Paint()
        ..color = ColoresNpcFuego.rasgos
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeCap = StrokeCap.round,
    );

    if (!_encendida) {
      final y = 63 + lagrima * 6;
      final gota = Path()
        ..moveTo(50, y - 2)
        ..quadraticBezierTo(51.7, y + 0.8, 50, y + 1.5)
        ..quadraticBezierTo(48.3, y + 0.8, 50, y - 2)
        ..close();
      canvas.drawPath(gota, _relleno(ColoresNpc.lagrima));
    }
  }

  @override
  bool shouldRepaint(PintorPrincesaFuego anterior) =>
      anterior.feliz != feliz ||
      anterior.meneo != meneo ||
      anterior.lagrima != lagrima ||
      anterior.copaEnAlto != copaEnAlto ||
      anterior.encogido != encogido;
}

/// Brasitas que suben alrededor de la princesa cuando festeja.
class PintorBrasasFestejo extends CustomPainter {
  const PintorBrasasFestejo({required this.tiempo});

  final double tiempo;

  /// Dónde sale cada brasa, en fracción del ancho.
  static const List<double> salidas = [0.12, 0.3, 0.72, 0.9, 0.5];

  /// Qué tan arriba va la brasa [indice] (0 abajo, 1 arriba); se repite.
  static double subida(double tiempo, int indice) =>
      (tiempo * 0.8 + indice * 0.23) % 1;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < salidas.length; i++) {
      final avance = subida(tiempo, i);
      final centro = Offset(
        size.width * salidas[i] + math.sin(tiempo * 5 + i) * 2,
        size.height * (0.85 - avance * 0.8),
      );
      final apagandose = 1 - avance;
      canvas.drawCircle(
        centro,
        1.2 + apagandose * 1.3,
        Paint()
          ..color = Color.lerp(
            const Color(0xFFE0381C),
            const Color(0xFFFFE27A),
            apagandose,
          )!.withValues(alpha: 0.35 + 0.6 * apagandose),
      );
    }
  }

  @override
  bool shouldRepaint(PintorBrasasFestejo anterior) => anterior.tiempo != tiempo;
}

/// La princesa de fuego en la tarjeta del ELO del Reino del Fuego: si subió
/// brinca con los brazos arriba entre brasas; si bajó, cabizbaja y apagada
/// bajo una nubecita que le llueve.
class NpcEloFuego extends StatelessWidget {
  const NpcEloFuego({
    super.key,
    required this.subio,
    required this.tiempo,
    this.igual = false,
  });

  final bool subio;

  /// El ELO no cambió: se encoge de hombros y dice «Ni fu ni fa».
  final bool igual;

  /// Lo ancho con el globito a un lado, cuando el ELO no cambió.
  static const double anchoDaIgual = 112;

  /// Segundos desde que empezó la animación.
  final double tiempo;

  static const double ancho = 72;
  static const double alto = 108;

  @override
  Widget build(BuildContext context) {
    if (igual) {
      return SizedBox(
        key: const Key('npc-elo-fuego-da-igual'),
        width: anchoDaIgual,
        height: alto,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: (ancho - tamanoPrincesaFuego.width) / 2,
              bottom: 0,
              child: CustomPaint(
                key: const Key('princesa-fuego'),
                size: tamanoPrincesaFuego,
                painter: PintorPrincesaFuego(
                  feliz: false,
                  encogido: true,
                  meneo: NpcsEloHelado.encogimiento(tiempo, 0),
                ),
              ),
            ),
            // El globito, junto a su cara.
            const Positioned(left: 52, top: 22, child: GloboDaIgual()),
          ],
        ),
      );
    }
    return SizedBox(
      key: Key(subio ? 'npc-elo-fuego-festeja' : 'npc-elo-fuego-triste'),
      width: ancho,
      height: alto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (subio)
            Positioned.fill(
              child: CustomPaint(
                key: const Key('brasas-festejo'),
                painter: PintorBrasasFestejo(tiempo: tiempo),
              ),
            )
          else
            Positioned(
              left: 10,
              top: 0,
              child: CustomPaint(
                size: const Size(44, 14),
                painter: PintorNubeTriste(tiempo: tiempo),
              ),
            ),
          Positioned(
            left: (ancho - tamanoPrincesaFuego.width) / 2,
            bottom: subio ? NpcsEloHelado.alturaSalto(tiempo, 0.6) : 0,
            child: Transform.rotate(
              // Cabizbaja: un poquito inclinada.
              angle: subio ? 0 : 0.06,
              child: CustomPaint(
                key: const Key('princesa-fuego'),
                size: tamanoPrincesaFuego,
                painter: PintorPrincesaFuego(
                  feliz: subio,
                  meneo: NpcsEloHelado.meneo(tiempo, 0.6),
                  lagrima: NpcsEloHelado.avanceLagrima(tiempo, 0.2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
