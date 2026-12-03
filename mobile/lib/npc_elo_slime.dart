import 'package:flutter/material.dart';
import 'package:brilliant_mobile/celebracion_elo.dart' show PintorNubeTriste;
import 'package:brilliant_mobile/npcs_elo_helado.dart'
    show GloboDaIgual, NpcsEloHelado;
import 'package:brilliant_mobile/pintores_npc.dart' show ColoresNpc;

/// Colores de la princesa de slime.
abstract final class ColoresNpcSlime {
  static const Color slime = Color(0xFFB8D23E);
  static const Color slimeSombra = Color(0xFF9DBB2C);
  static const Color slimeBrillo = Color(0xFFDDEB8E);
  static const Color panza = Color(0xFFF6BE4E);
  static const Color corona = Color(0xFFF4DE3A);
  static const Color tinta = Color(0xFF1B1B1B);
  static const Color boca = Color(0xFF3A1A10);
  static const Color lengua = Color(0xFFF07C6E);
}

/// Medidas en las que se dibuja en la tarjeta.
const Size tamanoPrincesaSlime = Size(52, 65);

/// Se dibuja en un espacio de 100 × 125, como su dibujo original.
const double _ancho = 100;
const double _alto = 125;

Paint _relleno(Color color) => Paint()..color = color;

Paint _linea(Color color, double grosor) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = grosor
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

final Paint _borde = _linea(ColoresNpcSlime.tinta, 2.2);

/// La pose de sus bracitos.
enum _Pose { festejo, triste, encogido, conCopa }

/// La princesa de slime: una gota de slime verde limón en forma de campana
/// que se derrite abajo en un charquito ondulado, con un brillito; un óvalo
/// anaranjado en la panza donde está su cara (ojitos y la boca abierta); una
/// corona amarilla que le rodea la cabeza con una espiga que termina en un
/// aro; y bracitos de slime. Feliz levanta los bracitos; triste se aplasta
/// un poco, como derritiéndose, y llora; encogida se encoge de hombros; con
/// la copa la alza con el bracito derecho.
class PintorPrincesaSlime extends CustomPainter {
  const PintorPrincesaSlime({
    required this.feliz,
    this.meneo = 0,
    this.lagrima = 0,
    this.encogido = false,
    this.copaEnAlto = false,
  });

  final bool feliz;

  /// De −1 a 1 al festejar (cómo se mueven los bracitos); de 0 a 1 encogida
  /// (cuánto sube los hombros).
  final double meneo;

  /// De 0 a 1: por dónde va bajando la lágrima cuando está triste.
  final double lagrima;

  /// «Da igual»: se encoge de hombros.
  final bool encogido;

  /// Alza la copa con el bracito derecho.
  final bool copaEnAlto;

  /// Dónde queda la punta del bracito que alza la copa (en su espacio de
  /// 100 × 125).
  static const Offset manoDeLaCopa = Offset(90, 34);

  _Pose get _pose {
    if (encogido) return _Pose.encogido;
    if (copaEnAlto) return _Pose.conCopa;
    return feliz ? _Pose.festejo : _Pose.triste;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pose = _pose;
    canvas
      ..save()
      ..scale(size.width / _ancho, size.height / _alto);
    if (pose == _Pose.triste) {
      // Triste se aplasta un poco hacia los lados, como derritiéndose.
      canvas
        ..translate(50, _alto)
        ..scale(1.08, 0.86)
        ..translate(-50, -_alto);
    } else if (pose == _Pose.festejo || pose == _Pose.conCopa) {
      // Contenta tiembla como gelatina: se estira y se aplasta.
      canvas
        ..translate(50, _alto)
        ..scale(1 - 0.035 * meneo, 1 + 0.045 * meneo)
        ..translate(-50, -_alto);
    }

    _charquitos(canvas);
    _bracitos(canvas, pose, atras: true);
    _cuerpo(canvas);
    _corona(canvas);
    _cara(canvas, pose);
    _bracitos(canvas, pose, atras: false);
    canvas.restore();
  }

  /// La gota de slime en forma de campana, el charquito ondulado de abajo,
  /// el óvalo anaranjado de la panza y un brillito arriba.
  void _cuerpo(Canvas canvas) {
    final cuerpo = Path()
      ..moveTo(51, 30)
      ..cubicTo(70, 30, 76, 45, 77, 60)
      ..cubicTo(78.5, 80, 84, 95, 92, 104)
      ..quadraticBezierTo(101, 111, 98.5, 115.5)
      // El borde de abajo, ondulado, como un charquito que se derrama.
      ..quadraticBezierTo(93, 121, 86, 118)
      ..quadraticBezierTo(80, 124, 72, 121)
      ..quadraticBezierTo(63, 125, 55, 121.5)
      ..quadraticBezierTo(46, 125, 38, 121)
      ..quadraticBezierTo(28, 124, 20, 119.5)
      ..quadraticBezierTo(12, 123, 5, 119)
      ..quadraticBezierTo(-1, 115, 5, 110)
      ..cubicTo(16, 100, 22, 80, 24.5, 60)
      ..cubicTo(26, 45, 32, 30, 51, 30)
      ..close();
    canvas.drawPath(
      cuerpo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFCDE35A),
            ColoresNpcSlime.slime,
            ColoresNpcSlime.slimeSombra,
          ],
          stops: [0, 0.45, 1],
        ).createShader(const Rect.fromLTWH(0, 30, 100, 95)),
    );
    const panza = Rect.fromLTWH(24, 58, 52, 58);
    canvas
      ..save()
      ..clipPath(cuerpo)
      // La panza anaranjada (sin borde, como en su dibujo), redondita.
      ..drawOval(
        panza,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.25, -0.35),
            radius: 0.85,
            colors: [Color(0xFFFAD27A), ColoresNpcSlime.panza],
          ).createShader(panza),
      )
      // Burbujitas dentro del slime, a los lados de la panza.
      ..drawCircle(
        const Offset(24, 103),
        2.2,
        _relleno(const Color(0x66F4FAD2)),
      )
      ..drawCircle(
        const Offset(28.5, 92),
        1.3,
        _relleno(const Color(0x66F4FAD2)),
      )
      ..drawCircle(
        const Offset(78, 100),
        1.7,
        _relleno(const Color(0x66F4FAD2)),
      )
      ..restore()
      ..drawPath(cuerpo, _borde);

    // Los brillos del slime: uno arriba del domo y otro por el costado.
    final brillo = _linea(const Color(0xB3FFFFFF), 2.6);
    canvas
      ..drawPath(
        Path()
          ..moveTo(56.5, 33.5)
          ..quadraticBezierTo(62.5, 34, 66.5, 38),
        brillo,
      )
      ..drawPath(
        Path()
          ..moveTo(71.5, 56)
          ..quadraticBezierTo(74.5, 68, 75.5, 82),
        _linea(const Color(0x8CFFFFFF), 2.6),
      )
      ..drawCircle(
        const Offset(72, 50.5),
        1.5,
        _relleno(const Color(0xCCFFFFFF)),
      );
  }

  /// Dos gotitas de slime en el piso, una a cada lado.
  void _charquitos(Canvas canvas) {
    for (final (centro, ancho) in const [
      (Offset(-5, 120.5), 8.0),
      (Offset(105, 119.5), 6.5),
    ]) {
      final gotita = Path()
        ..addOval(
          Rect.fromCenter(center: centro, width: ancho, height: ancho * 0.5),
        );
      canvas
        ..drawPath(gotita, _relleno(ColoresNpcSlime.slime))
        ..drawPath(gotita, _linea(ColoresNpcSlime.tinta, 1.6));
    }
  }

  /// La corona: una banda amarilla que rodea la cabeza y una espiga que sube
  /// desde arriba y termina en un aro.
  void _corona(Canvas canvas) {
    final banda = Path()
      ..moveTo(26.5, 46)
      ..quadraticBezierTo(51, 30, 75.5, 46);
    canvas
      ..drawPath(banda, _linea(ColoresNpcSlime.tinta, 8.8))
      ..drawPath(banda, _linea(ColoresNpcSlime.corona, 6.2))
      // Su brillito.
      ..drawPath(
        Path()
          ..moveTo(33, 41)
          ..quadraticBezierTo(41, 36, 47, 35),
        _linea(const Color(0xCCFFF8C8), 1.4),
      );
    final espiga = Path()
      ..moveTo(46, 33)
      ..quadraticBezierTo(50, 28, 50, 13)
      ..lineTo(52.4, 13)
      ..quadraticBezierTo(52.4, 28, 56.4, 33)
      ..close();
    canvas
      ..drawPath(espiga, _relleno(ColoresNpcSlime.corona))
      ..drawPath(espiga, _linea(ColoresNpcSlime.tinta, 1.8));
    // El aro de arriba.
    final aro = Rect.fromCenter(
      center: const Offset(51.2, 7.5),
      width: 7,
      height: 11,
    );
    canvas
      ..drawOval(aro, _linea(ColoresNpcSlime.tinta, 5))
      ..drawOval(aro, _linea(ColoresNpcSlime.corona, 2.6));
  }

  /// Los ojitos, la boca y, si está triste, una lágrima.
  void _cara(Canvas canvas, _Pose pose) {
    final tinta = _relleno(ColoresNpcSlime.tinta);
    final bajan = pose == _Pose.triste ? 1.4 : 0.0;
    canvas
      ..drawCircle(Offset(42.5, 61 + bajan), 2, tinta)
      ..drawCircle(Offset(56, 60.5 + bajan), 2, tinta);
    switch (pose) {
      case _Pose.festejo || _Pose.conCopa:
        final abierta = Path()
          ..moveTo(45.5, 65.5)
          ..lineTo(54.5, 65)
          ..quadraticBezierTo(54, 72.5, 50, 72.5)
          ..quadraticBezierTo(46, 72.5, 45.5, 65.5)
          ..close();
        canvas
          ..drawPath(abierta, _relleno(ColoresNpcSlime.boca))
          ..save()
          ..clipPath(abierta)
          ..drawOval(
            Rect.fromCenter(
              center: const Offset(50, 72.5),
              width: 7,
              height: 5,
            ),
            _relleno(ColoresNpcSlime.lengua),
          )
          ..restore()
          ..drawPath(abierta, _linea(ColoresNpcSlime.tinta, 1.4));
      case _Pose.encogido:
        canvas.drawLine(
          const Offset(45.5, 68),
          const Offset(54.5, 67.3),
          _linea(ColoresNpcSlime.tinta, 1.8),
        );
      case _Pose.triste:
        canvas.drawPath(
          Path()
            ..moveTo(45.5, 70)
            ..quadraticBezierTo(50, 65.5, 54.5, 70),
          _linea(ColoresNpcSlime.tinta, 1.8),
        );
        final y = 66 + lagrima * 7;
        canvas.drawPath(
          Path()
            ..moveTo(40, y - 2.4)
            ..quadraticBezierTo(42, y + 1, 40, y + 2)
            ..quadraticBezierTo(38, y + 1, 40, y - 2.4)
            ..close(),
          _relleno(ColoresNpc.lagrima),
        );
    }
  }

  /// Los bracitos de slime. Como en su dibujo, descansando son dos rayitas
  /// curvas sobre la panza; al moverse salen como bracitos de slime.
  void _bracitos(Canvas canvas, _Pose pose, {required bool atras}) {
    final m = meneo;
    switch (pose) {
      case _Pose.triste:
        // Caídos: las dos rayitas curvas sobre la panza, como en su dibujo.
        if (atras) return;
        final raya = _linea(ColoresNpcSlime.tinta, 2);
        canvas
          ..drawPath(
            Path()
              ..moveTo(33, 72)
              ..quadraticBezierTo(30.5, 80, 34, 88),
            raya,
          )
          ..drawPath(
            Path()
              ..moveTo(67, 72)
              ..quadraticBezierTo(69.5, 80, 66, 88),
            raya,
          );
      case _Pose.festejo:
        if (!atras) return;
        _bracito(canvas, const Offset(28, 68), Offset(10 + m * 3, 44));
        _bracito(canvas, const Offset(73, 68), Offset(91 - m * 3, 44));
      case _Pose.encogido:
        if (!atras) return;
        _bracito(canvas, const Offset(27, 78), Offset(6, 70 - m * 4));
        _bracito(canvas, const Offset(74, 78), Offset(95, 70 - m * 4));
      case _Pose.conCopa:
        if (!atras) return;
        _bracito(canvas, const Offset(28, 68), Offset(10 + m * 3, 46));
        _bracito(canvas, const Offset(73, 66), manoDeLaCopa);
    }
  }

  /// Un bracito de slime: grueso donde sale del cuerpo y redondito en la
  /// punta.
  void _bracito(Canvas canvas, Offset desde, Offset hasta) {
    final camino = Path()
      ..moveTo(desde.dx, desde.dy)
      ..quadraticBezierTo(
        (desde.dx + hasta.dx) / 2 + (hasta.dx > 50 ? 4 : -4),
        (desde.dy + hasta.dy) / 2 + 4,
        hasta.dx,
        hasta.dy,
      );
    canvas
      ..drawPath(camino, _linea(ColoresNpcSlime.tinta, 9.5))
      ..drawPath(camino, _linea(ColoresNpcSlime.slime, 6.5));
  }

  @override
  bool shouldRepaint(PintorPrincesaSlime anterior) =>
      anterior.feliz != feliz ||
      anterior.meneo != meneo ||
      anterior.lagrima != lagrima ||
      anterior.encogido != encogido ||
      anterior.copaEnAlto != copaEnAlto;
}

/// La princesa de slime en la tarjeta del ELO del Reino de Slime: si subió
/// brinca con los bracitos arriba; si bajó se aplasta y llora bajo una
/// nubecita; si quedó igual se encoge de hombros: «Ni fu ni fa».
class NpcEloSlime extends StatelessWidget {
  const NpcEloSlime({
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

  static const double ancho = 72;
  static const double alto = 84;

  /// Lo ancho con el globito a un lado, cuando el ELO no cambió.
  static const double anchoDaIgual = 120;

  @override
  Widget build(BuildContext context) {
    final festeja = subio && !igual;
    final triste = !subio && !igual;
    return SizedBox(
      key: Key(
        igual
            ? 'npc-elo-slime-da-igual'
            : subio
            ? 'npc-elo-slime-festeja'
            : 'npc-elo-slime-triste',
      ),
      width: igual ? anchoDaIgual : ancho,
      height: alto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (triste)
            Positioned(
              left: 14,
              top: 0,
              child: CustomPaint(
                size: const Size(44, 14),
                painter: PintorNubeTriste(tiempo: tiempo),
              ),
            ),
          Positioned(
            left: (ancho - tamanoPrincesaSlime.width) / 2,
            bottom: festeja ? NpcsEloHelado.alturaSalto(tiempo, 0.4) : 0,
            child: CustomPaint(
              key: const Key('princesa-slime'),
              size: tamanoPrincesaSlime,
              painter: PintorPrincesaSlime(
                feliz: festeja,
                encogido: igual,
                meneo: igual
                    ? NpcsEloHelado.encogimiento(tiempo, 0)
                    : NpcsEloHelado.meneo(tiempo, 0.4),
                lagrima: NpcsEloHelado.avanceLagrima(tiempo, 0.2),
              ),
            ),
          ),
          if (igual) const Positioned(left: 60, top: 6, child: GloboDaIgual()),
        ],
      ),
    );
  }
}
