import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:brilliant_mobile/celebracion_elo.dart' show PintorNubeTriste;
import 'package:brilliant_mobile/npcs_elo_helado.dart'
    show GloboDaIgual, NpcsEloHelado;
import 'package:brilliant_mobile/pintores_npc.dart' show ColoresNpc;

/// Colores de la princesa de chicle y del mayordomo de menta.
abstract final class ColoresNpcDulce {
  static const Color contorno = Color(0xFF5E1A4C);
  static const Color pelo = Color(0xFFF466BA);
  static const Color peloSombra = Color(0xFFE0469E);
  static const Color piel = Color(0xFFF9C2DC);
  static const Color vestido = Color(0xFFD41FA6);
  static const Color vestidoSombra = Color(0xFFB3168A);
  static const Color mangas = Color(0xFFEE52C2);
  static const Color cinturon = Color(0xFF9E1279);
  static const Color corona = Color(0xFFF5C518);
  static const Color gemaCorona = Color(0xFF8FE0F5);

  static const Color tinta = Color(0xFF1B1B1B);
  static const Color menta = Color(0xFFE83A4A);
  static const Color traje = Color(0xFF2F5A8C);
  static const Color trajeOscuro = Color(0xFF244A75);
}

/// Medidas en las que se dibuja cada uno en la tarjeta.
const Size tamanoPrincesaDulce = Size(40, 80);
const Size tamanoMentita = Size(38, 53);

// Cada uno se dibuja en su propio espacio y luego se escala.
const double _anchoPrincesa = 100;
const double _altoPrincesa = 200;
const double _anchoMentita = 100;
const double _altoMentita = 140;

Paint _relleno(Color color) => Paint()..color = color;

Paint _linea(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _figura(Canvas canvas, Path figura, Paint relleno, Paint borde) {
  canvas
    ..drawPath(figura, relleno)
    ..drawPath(figura, borde);
}

/// Una lagrimita que va bajando según [avance] (0 a 1).
void _lagrima(Canvas canvas, Offset desde, double avance, double tamano) {
  final y = desde.dy + avance * tamano * 3;
  final gota = Path()
    ..moveTo(desde.dx, y - tamano)
    ..quadraticBezierTo(
      desde.dx + tamano * 0.8,
      y + tamano * 0.4,
      desde.dx,
      y + tamano * 0.8,
    )
    ..quadraticBezierTo(
      desde.dx - tamano * 0.8,
      y + tamano * 0.4,
      desde.dx,
      y - tamano,
    )
    ..close();
  canvas.drawPath(gota, _relleno(ColoresNpc.lagrima));
}

/// La pose de los brazos de cada personaje.
enum _Pose { festejo, triste, encogido, conCopa }

_Pose _pose({
  required bool feliz,
  required bool encogido,
  required bool copaEnAlto,
}) {
  if (encogido) return _Pose.encogido;
  if (copaEnAlto) return _Pose.conCopa;
  return feliz ? _Pose.festejo : _Pose.triste;
}

/// La princesa de chicle, en estilo tierno: un pelo coral rosado ancho,
/// redondo arriba y que cae recto hasta abajo; una corona dorada en la frente
/// con una espiga al centro que termina en un aro; la cara grande rosa
/// durazno con el flequillo encima, ojitos y la boca abierta sonriendo; un
/// vestido fucsia con cuello redondito, cinturón morado y falda larga; todo
/// con un contorno café cálido. Feliz junta los puños frente al pecho,
/// emocionada; triste deja caer los brazos y llora; encogida se encoge de
/// hombros; con la copa la alza con la mano derecha.
class PintorPrincesaDulce extends CustomPainter {
  const PintorPrincesaDulce({
    required this.feliz,
    this.meneo = 0,
    this.lagrima = 0,
    this.encogido = false,
    this.copaEnAlto = false,
  });

  final bool feliz;

  /// De −1 a 1 al festejar (cómo se mueven los puños); de 0 a 1 encogida
  /// (cuánto sube los hombros).
  final double meneo;

  /// De 0 a 1: por dónde va bajando la lágrima cuando está triste.
  final double lagrima;

  /// «Da igual»: se encoge de hombros con las palmas hacia arriba.
  final bool encogido;

  /// Alza la copa de la victoria con la mano derecha.
  final bool copaEnAlto;

  /// Dónde queda la mano que alza la copa (en su espacio de 100 × 200).
  static const Offset manoDeLaCopa = Offset(78, 56);

  // Sus colores, de tonos pastel, y el contorno café cálido.
  static const Color pelo = Color(0xFFF28B98);
  static const Color peloSombra = Color(0xFFE67585);
  static const Color piel = Color(0xFFF9C6C4);
  static const Color vestido = Color(0xFFE3559C);
  static const Color vestidoSombra = Color(0xFFCF4489);
  static const Color cuello = Color(0xFFF287BA);
  static const Color cinturon = Color(0xFF9257BE);
  static const Color corona = Color(0xFFF3C84B);
  static const Color contorno = Color(0xFF7A4535);
  static const Color boca = Color(0xFF5A2626);
  static const Color lengua = Color(0xFFF07C8E);

  static final Paint _borde = _linea(contorno, 1.8);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _anchoPrincesa, size.height / _altoPrincesa);
    final pose = _pose(
      feliz: feliz,
      encogido: encogido,
      copaEnAlto: copaEnAlto,
    );

    _pelo(canvas);
    _vestido(canvas);
    _cabeza(canvas, pose);
    _brazos(canvas, pose);
    canvas.restore();
  }

  /// El pelo: ancho, redondo arriba, cae recto por los lados hasta abajo y
  /// se abre apenas en las puntas.
  void _pelo(Canvas canvas) {
    final melena = Path()
      ..moveTo(50, 21)
      ..cubicTo(72, 21, 86, 32, 87, 52)
      ..cubicTo(87.5, 100, 87, 150, 88.5, 192)
      ..quadraticBezierTo(89, 199, 83, 199)
      ..lineTo(17, 199)
      ..quadraticBezierTo(11, 199, 11.5, 192)
      ..cubicTo(13, 150, 12.5, 100, 13, 52)
      ..cubicTo(14, 32, 28, 21, 50, 21)
      ..close();
    _figura(
      canvas,
      melena,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [pelo, peloSombra],
        ).createShader(const Rect.fromLTWH(11, 21, 78, 178)),
      _borde,
    );
    // Dos líneas suaves de las mechas, a los lados.
    final mechas = _linea(const Color(0xFFD9667A), 1.2);
    canvas
      ..drawLine(const Offset(20, 90), const Offset(19, 192), mechas)
      ..drawLine(const Offset(80, 90), const Offset(81, 192), mechas);
  }

  /// El vestido fucsia: corpiño, cinturón morado, falda larga que se abre un
  /// poquito y el cuello redondito.
  void _vestido(Canvas canvas) {
    _figura(
      canvas,
      Path()
        ..moveTo(35, 76)
        ..lineTo(66, 76)
        ..cubicTo(67, 88, 67, 96, 67, 103)
        ..cubicTo(68.5, 140, 70.5, 170, 72.5, 199)
        ..lineTo(29.5, 199)
        ..cubicTo(31.5, 170, 33, 140, 34.5, 103)
        ..cubicTo(34.5, 96, 34, 88, 35, 76)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [vestido, vestidoSombra],
        ).createShader(const Rect.fromLTWH(29, 76, 44, 123)),
      _borde,
    );
    _figura(
      canvas,
      Path()..addRect(const Rect.fromLTRB(34.3, 101.5, 67.2, 107.5)),
      _relleno(cinturon),
      _borde,
    );
    // El cuello redondito, en dos solapitas.
    for (final lado in [-1.0, 1.0]) {
      _figura(
        canvas,
        Path()
          ..moveTo(50.5, 75.5)
          ..quadraticBezierTo(50.5 + lado * 9, 74, 50.5 + lado * 8.5, 79)
          ..quadraticBezierTo(50.5 + lado * 4, 83.5, 50.5, 80)
          ..close(),
        _relleno(cuello),
        _borde,
      );
    }
  }

  /// La cara grande con el flequillo, la corona, los ojitos y la boca.
  void _cabeza(Canvas canvas, _Pose pose) {
    // La cara.
    _figura(
      canvas,
      Path()..addRRect(
        RRect.fromLTRBR(31.5, 34, 69.5, 77, const Radius.circular(17)),
      ),
      _relleno(piel),
      _borde,
    );
    // El flequillo: tapa la frente con un borde redondeado.
    _figura(
      canvas,
      Path()
        ..moveTo(29, 58)
        ..cubicTo(28, 38, 38, 30, 50.5, 30)
        ..cubicTo(63, 30, 73, 38, 72, 58)
        ..cubicTo(68, 47, 61, 43.5, 50.5, 43.5)
        ..cubicTo(40, 43.5, 33, 47, 29, 58)
        ..close(),
      _relleno(pelo),
      _borde,
    );

    // La corona: una banda dorada en la frente y una espiga al centro, ancha
    // abajo y fina arriba, que termina en un aro.
    final dorado = _relleno(corona);
    _figura(
      canvas,
      Path()
        ..moveTo(26, 40)
        ..quadraticBezierTo(50.5, 23, 75, 40)
        ..lineTo(73.5, 44.5)
        ..quadraticBezierTo(50.5, 30, 27.5, 44.5)
        ..close(),
      dorado,
      _borde,
    );
    _figura(
      canvas,
      Path()
        ..moveTo(44.5, 33)
        ..quadraticBezierTo(49, 26, 49.6, 10)
        ..lineTo(51.4, 10)
        ..quadraticBezierTo(52, 26, 56.5, 33)
        ..close(),
      dorado,
      _borde,
    );
    canvas
      ..drawCircle(const Offset(50.5, 6.5), 3.6, dorado)
      ..drawCircle(const Offset(50.5, 6.5), 3.6, _borde)
      ..drawCircle(
        const Offset(50.5, 6.5),
        1.4,
        _relleno(const Color(0xFFFFF4C9)),
      )
      ..drawCircle(const Offset(50.5, 6.5), 1.4, _linea(contorno, 1));

    // Los ojitos.
    final tinta = _relleno(contorno);
    final triste = pose == _Pose.triste;
    final bajan = triste ? 1.2 : 0.0;
    canvas
      ..drawCircle(Offset(43.5, 56 + bajan), 1.9, tinta)
      ..drawCircle(Offset(58, 56 + bajan), 1.9, tinta);

    // La boca: abierta y sonriente al festejar o con la copa; recta si le da
    // igual; hacia abajo si está triste.
    switch (pose) {
      case _Pose.festejo || _Pose.conCopa:
        final abierta = Path()
          ..moveTo(46.5, 61.5)
          ..lineTo(55.5, 61.5)
          ..quadraticBezierTo(55, 69.5, 51, 69.5)
          ..quadraticBezierTo(47, 69.5, 46.5, 61.5)
          ..close();
        canvas
          ..drawPath(abierta, _relleno(boca))
          ..save()
          ..clipPath(abierta)
          ..drawOval(
            Rect.fromCenter(
              center: const Offset(51, 69.5),
              width: 7,
              height: 5,
            ),
            _relleno(lengua),
          )
          ..restore()
          ..drawPath(abierta, _linea(contorno, 1.2));
      case _Pose.encogido:
        canvas.drawLine(
          const Offset(47, 64),
          const Offset(55, 63.4),
          _linea(contorno, 1.4),
        );
      case _Pose.triste:
        canvas.drawPath(
          Path()
            ..moveTo(47, 65.5)
            ..quadraticBezierTo(51, 61.5, 55, 65.5),
          _linea(contorno, 1.4),
        );
        _lagrima(canvas, const Offset(41.5, 61), lagrima, 2.2);
    }
  }

  /// Los brazos: feliz junta los puños frente al pecho, emocionada.
  void _brazos(Canvas canvas, _Pose pose) {
    const hombroIzq = Offset(36, 84);
    const hombroDer = Offset(65.5, 84);
    final m = meneo;
    // Los puños frente al pecho, subiendo y bajando un poquito.
    final punoIzq = Offset(41, 80 - m * 1.5);
    final punoDer = Offset(60.5, 80 + m * 1.5);
    final (codoIzq, manoIzq, codoDer, manoDer) = switch (pose) {
      _Pose.festejo => (
        const Offset(32, 98),
        punoIzq,
        const Offset(69.5, 98),
        punoDer,
      ),
      _Pose.triste => (
        const Offset(32, 101),
        const Offset(33, 118),
        const Offset(69.5, 101),
        const Offset(68.5, 118),
      ),
      _Pose.encogido => (
        const Offset(29, 100),
        Offset(20, 90 - m * 3),
        const Offset(72.5, 100),
        Offset(81, 90 - m * 3),
      ),
      _Pose.conCopa => (
        const Offset(32, 98),
        punoIzq,
        const Offset(74, 73),
        manoDeLaCopa,
      ),
    };
    _brazo(canvas, hombroIzq, codoIzq, manoIzq);
    _brazo(canvas, hombroDer, codoDer, manoDer);
  }

  void _brazo(Canvas canvas, Offset hombro, Offset codo, Offset mano) {
    final camino = Path()
      ..moveTo(hombro.dx, hombro.dy)
      ..quadraticBezierTo(codo.dx, codo.dy, mano.dx, mano.dy);
    canvas
      ..drawPath(camino, _linea(contorno, 6.6))
      ..drawPath(camino, _linea(piel, 3.8));
    // El puñito redondo.
    _figura(
      canvas,
      Path()..addOval(Rect.fromCircle(center: mano, radius: 3.6)),
      _relleno(piel),
      _borde,
    );
  }

  @override
  bool shouldRepaint(PintorPrincesaDulce anterior) =>
      anterior.feliz != feliz ||
      anterior.meneo != meneo ||
      anterior.lagrima != lagrima ||
      anterior.encogido != encogido ||
      anterior.copaEnAlto != copaEnAlto;
}

/// El mayordomo de menta: un dulce de menta redondo, blanco con picos rojos
/// alrededor, ojos de círculo hueco y una sonrisita; la mitad de abajo es su
/// traje azul marino con camisa blanca, botones y moño rojo; brazos y
/// piernas delgados, con manos y zapatos rojos. Feliz levanta los brazos;
/// triste los baja y llora; encogido abre los brazos con las palmas arriba;
/// con la copa la sostiene con la mano izquierda.
class PintorMentita extends CustomPainter {
  const PintorMentita({
    required this.feliz,
    this.meneo = 0,
    this.lagrima = 0,
    this.encogido = false,
    this.copaEnAlto = false,
  });

  final bool feliz;

  /// De −1 a 1 al festejar; de 0 a 1 encogido (cuánto sube los hombros).
  final double meneo;

  /// De 0 a 1: por dónde va bajando la lágrima cuando está triste.
  final double lagrima;

  /// «Da igual»: abre los brazos con las palmas hacia arriba.
  final bool encogido;

  /// Sostiene la copa con la mano izquierda.
  final bool copaEnAlto;

  /// Dónde queda la mano que sostiene la copa (en su espacio de 100 × 140).
  static const Offset manoDeLaCopa = Offset(-12, -2);

  /// Dónde está el centro del dulce y qué tan grande es.
  static const Offset centro = Offset(50, 50);
  static const double radio = 45;

  /// Hacia dónde apunta cada pico rojo (en grados; 0 es a la derecha).
  static const List<double> picos = [-165, -128, -92, -55, -18, 14, 168];

  static final Paint _borde = _linea(ColoresNpcDulce.tinta, 2);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _anchoMentita, size.height / _altoMentita);
    final pose = _pose(
      feliz: feliz,
      encogido: encogido,
      copaEnAlto: copaEnAlto,
    );

    // Su sombrita en el piso.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 134), width: 76, height: 9),
      _relleno(const Color(0x33000000)),
    );

    // Las piernas y los zapatos rojos.
    for (final (cadera, pie) in const [
      (Offset(42, 92), Offset(39, 124)),
      (Offset(58, 92), Offset(61, 124)),
    ]) {
      canvas
        ..drawLine(cadera, pie, _linea(ColoresNpcDulce.tinta, 8.5))
        ..drawLine(cadera, pie, _linea(ColoresNpcDulce.traje, 5.5));
      _figura(
        canvas,
        Path()..addOval(
          Rect.fromCenter(
            center: pie + Offset(pie.dx < 50 ? -2 : 2, 3),
            width: 13,
            height: 7,
          ),
        ),
        _relleno(ColoresNpcDulce.menta),
        _borde,
      );
    }

    // El dulce: blanco con picos rojos alrededor.
    final circulo = Path()
      ..addOval(Rect.fromCircle(center: centro, radius: radio));
    canvas
      ..drawPath(circulo, _relleno(Colors.white))
      ..save()
      ..clipPath(circulo);
    for (final grados in picos) {
      final a = grados * math.pi / 180;
      Offset en(double angulo, double r) =>
          centro + Offset(math.cos(angulo), math.sin(angulo)) * r;
      final pico = Path()
        ..moveTo(en(a - 0.17, radio + 2).dx, en(a - 0.17, radio + 2).dy)
        ..lineTo(en(a, radio - 13).dx, en(a, radio - 13).dy)
        ..lineTo(en(a + 0.17, radio + 2).dx, en(a + 0.17, radio + 2).dy)
        ..close();
      canvas
        ..drawPath(pico, _relleno(ColoresNpcDulce.menta))
        ..drawPath(pico, _linea(ColoresNpcDulce.tinta, 1.2));
    }
    // El traje azul cubre la mitad de abajo.
    canvas
      ..drawRect(
        const Rect.fromLTRB(0, 57, 100, 100),
        _relleno(ColoresNpcDulce.traje),
      )
      ..drawLine(
        const Offset(0, 57),
        const Offset(100, 57),
        _linea(ColoresNpcDulce.tinta, 1.6),
      )
      // Una sombra a la derecha, que lo hace ver redondo.
      ..drawOval(
        const Rect.fromLTWH(70, 20, 40, 80),
        _relleno(const Color(0x14000000)),
      )
      ..restore();

    // La camisa blanca con sus botones y el moño rojo.
    _figura(
      canvas,
      Path()
        ..moveTo(45.5, 57.5)
        ..lineTo(54.5, 57.5)
        ..lineTo(50, 73)
        ..close(),
      _relleno(Colors.white),
      _linea(ColoresNpcDulce.tinta, 1.2),
    );
    for (final y in [63.0, 67.5]) {
      canvas.drawCircle(Offset(50, y), 1, _relleno(ColoresNpcDulce.tinta));
    }
    for (final lado in [-1.0, 1.0]) {
      _figura(
        canvas,
        Path()
          ..moveTo(50, 58)
          ..lineTo(50 + lado * 8, 53.5)
          ..lineTo(50 + lado * 8, 62.5)
          ..close(),
        _relleno(ColoresNpcDulce.menta),
        _linea(ColoresNpcDulce.tinta, 1.2),
      );
    }
    canvas
      ..drawCircle(const Offset(50, 58), 2.2, _relleno(ColoresNpcDulce.menta))
      ..drawCircle(
        const Offset(50, 58),
        2.2,
        _linea(ColoresNpcDulce.tinta, 1.2),
      )
      ..drawPath(circulo, _borde);

    _cara(canvas, pose);
    _brazos(canvas, pose);
    canvas.restore();
  }

  void _cara(Canvas canvas, _Pose pose) {
    final ojo = _linea(ColoresNpcDulce.tinta, 1.6);
    final ojoBlanco = _relleno(Colors.white);
    for (final x in [39.0, 61.0]) {
      canvas
        ..drawCircle(Offset(x, 40), 3.3, ojoBlanco)
        ..drawCircle(Offset(x, 40), 3.3, ojo);
    }
    final boca = Path();
    switch (pose) {
      case _Pose.triste:
        // Cejas tristes, boca hacia abajo y una lágrima.
        canvas
          ..drawLine(const Offset(35, 34), const Offset(42, 32), ojo)
          ..drawLine(const Offset(58, 32), const Offset(65, 34), ojo);
        boca
          ..moveTo(45.5, 49)
          ..quadraticBezierTo(50, 45.5, 54.5, 49);
        canvas.drawPath(boca, ojo);
        _lagrima(canvas, const Offset(37, 46), lagrima, 2.4);
      case _Pose.encogido:
        // Cejas levantadas y boca recta: «ni modo».
        canvas
          ..drawLine(const Offset(35, 32.5), const Offset(43, 32.5), ojo)
          ..drawLine(const Offset(57, 32.5), const Offset(65, 32.5), ojo);
        boca
          ..moveTo(45.5, 47)
          ..lineTo(54.5, 46.4);
        canvas.drawPath(boca, ojo);
      case _Pose.festejo || _Pose.conCopa:
        boca
          ..moveTo(45.5, 45.5)
          ..quadraticBezierTo(50, 49.5, 54.5, 45.5);
        canvas.drawPath(boca, ojo);
    }
  }

  void _brazos(Canvas canvas, _Pose pose) {
    const hombroIzq = Offset(9, 62);
    const hombroDer = Offset(91, 62);
    final m = meneo;
    final (manoIzq, manoDer) = switch (pose) {
      _Pose.festejo => (Offset(2, 30 + m * 2.5), Offset(98, 30 - m * 2.5)),
      _Pose.triste => (const Offset(10, 102), const Offset(90, 102)),
      _Pose.encogido => (Offset(-3, 56 - m * 3), Offset(103, 56 - m * 3)),
      _Pose.conCopa => (manoDeLaCopa, const Offset(98, 30)),
    };
    for (final (hombro, mano) in [(hombroIzq, manoIzq), (hombroDer, manoDer)]) {
      canvas
        ..drawLine(hombro, mano, _linea(ColoresNpcDulce.tinta, 6.5))
        ..drawLine(hombro, mano, _linea(ColoresNpcDulce.traje, 4));
      // El puño blanco de la camisa y la mano roja.
      final direccion = (mano - hombro) / (mano - hombro).distance;
      final puno = mano - direccion * 3;
      canvas
        ..drawLine(puno, mano, _linea(ColoresNpcDulce.tinta, 6.5))
        ..drawLine(puno, mano, _linea(Colors.white, 4));
      _figura(
        canvas,
        Path()..addOval(
          Rect.fromCircle(center: mano + direccion * 2.5, radius: 3.4),
        ),
        _relleno(ColoresNpcDulce.menta),
        _linea(ColoresNpcDulce.tinta, 1.4),
      );
    }
  }

  @override
  bool shouldRepaint(PintorMentita anterior) =>
      anterior.feliz != feliz ||
      anterior.meneo != meneo ||
      anterior.lagrima != lagrima ||
      anterior.encogido != encogido ||
      anterior.copaEnAlto != copaEnAlto;
}

/// La princesa de chicle y el mayordomo de menta en la tarjeta del ELO del
/// Reino Dulce: si subió brincan festejando; si bajó, cabizbajos y llorando
/// bajo una nubecita; si quedó igual, se encogen de hombros: «Ni fu ni fa».
class NpcsEloDulce extends StatelessWidget {
  const NpcsEloDulce({
    super.key,
    required this.subio,
    required this.tiempo,
    this.igual = false,
  });

  final bool subio;

  /// Segundos desde que empezó la animación.
  final double tiempo;

  /// El ELO no cambió.
  final bool igual;

  static const double ancho = 96;
  static const double alto = 86;

  @override
  Widget build(BuildContext context) {
    final festejan = subio && !igual;
    final tristes = !subio && !igual;
    final hombros = NpcsEloHelado.encogimiento(tiempo, 0);
    return SizedBox(
      key: Key(
        igual
            ? 'npcs-elo-dulce-da-igual'
            : subio
            ? 'npcs-elo-dulce-festejan'
            : 'npcs-elo-dulce-tristes',
      ),
      width: ancho,
      height: alto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (tristes)
            Positioned(
              left: 46,
              top: 8,
              child: CustomPaint(
                size: const Size(48, 16),
                painter: PintorNubeTriste(tiempo: tiempo),
              ),
            ),
          Positioned(
            left: 2,
            bottom: festejan ? NpcsEloHelado.alturaSalto(tiempo, 0) : 0,
            child: Transform.rotate(
              angle: tristes ? 0.05 : 0,
              child: CustomPaint(
                key: const Key('princesa-dulce'),
                size: tamanoPrincesaDulce,
                painter: PintorPrincesaDulce(
                  feliz: festejan,
                  encogido: igual,
                  meneo: igual ? hombros : NpcsEloHelado.meneo(tiempo, 0),
                  lagrima: NpcsEloHelado.avanceLagrima(tiempo, 0),
                ),
              ),
            ),
          ),
          Positioned(
            left: 52,
            bottom: festejan ? NpcsEloHelado.alturaSalto(tiempo, 1.3) : 0,
            child: Transform.rotate(
              angle: tristes ? -0.06 : 0,
              child: CustomPaint(
                key: const Key('mentita'),
                size: tamanoMentita,
                painter: PintorMentita(
                  feliz: festejan,
                  encogido: igual,
                  meneo: igual
                      ? NpcsEloHelado.encogimiento(tiempo, 0.8)
                      : NpcsEloHelado.meneo(tiempo, 1.3),
                  lagrima: NpcsEloHelado.avanceLagrima(tiempo, 0.5),
                ),
              ),
            ),
          ),
          if (igual) const Positioned(left: 40, top: 2, child: GloboDaIgual()),
        ],
      ),
    );
  }
}
