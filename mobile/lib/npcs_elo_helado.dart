import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:brilliant_mobile/celebracion_elo.dart' show PintorNubeTriste;
import 'package:brilliant_mobile/pintores_npc.dart' show ColoresNpc;

/// Colores del rey de hielo y su pingüino.
abstract final class ColoresNpcHelado {
  static const Color contorno = Color(0xFF1B1B1B);
  static const Color pielHielo = Color(0xFF8CCBEB);
  static const Color barba = Color(0xFFF3EFF5);
  static const Color sombraBarba = Color(0xFFDCD6E2);
  static const Color tunica = Color(0xFF1F3FA8);
  static const Color corona = Color(0xFFF2C80F);
  static const Color sombraCorona = Color(0xFFD9A900);
  static const Color gema = Color(0xFFB3121F);
  static const Color brilloGema = Color(0xFFE8475A);
  static const Color pinguino = Color(0xFF15192B);
  static const Color pico = Color(0xFFF2C421);
  static const Color cadena = Color(0xFFF0B52A);
  static const Color medallon = Color(0xFF5BE0B0);
}

/// Medidas en las que se dibuja cada uno.
const Size tamanoReyHielo = Size(44, 64);
const Size tamanoPinguino = Size(32, 40);

Paint _relleno(Color color) => Paint()..color = color;

final Paint _linea = Paint()
  ..color = ColoresNpcHelado.contorno
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.1
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _figura(Canvas canvas, Path figura, Color color) {
  canvas
    ..drawPath(figura, _relleno(color))
    ..drawPath(figura, _linea);
}

/// Un brazo o aleta: trazo negro grueso con el color encima.
void _brazo(Canvas canvas, Offset desde, Offset hasta, Color color, double g) {
  canvas
    ..drawLine(
      desde,
      hasta,
      Paint()
        ..color = ColoresNpcHelado.contorno
        ..strokeWidth = g + 1.6
        ..strokeCap = StrokeCap.round,
    )
    ..drawLine(
      desde,
      hasta,
      Paint()
        ..color = color
        ..strokeWidth = g
        ..strokeCap = StrokeCap.round,
    );
}

/// Un ojo grande y redondo con su pupila y su brillito; triste mira hacia
/// abajo.
void _ojo(
  Canvas canvas,
  Offset centro,
  double radio, {
  required bool feliz,
  double grosor = 1.1,
}) {
  final pupila = centro + Offset(0, feliz ? radio * 0.05 : radio * 0.35);
  canvas
    ..drawCircle(centro, radio, _relleno(Colors.white))
    ..drawCircle(
      centro,
      radio,
      Paint()
        ..color = ColoresNpcHelado.contorno
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor,
    )
    ..drawCircle(pupila, radio * 0.52, _relleno(ColoresNpcHelado.contorno))
    ..drawCircle(
      pupila + Offset(radio * 0.18, -radio * 0.2),
      radio * 0.18,
      _relleno(Colors.white),
    );
}

/// Una lagrimita que va bajando según [avance] (0 a 1).
void _lagrima(Canvas canvas, Offset desde, double avance) {
  final y = desde.dy + avance * 5;
  final gota = Path()
    ..moveTo(desde.dx, y - 1.6)
    ..quadraticBezierTo(desde.dx + 1.3, y + 0.6, desde.dx, y + 1.2)
    ..quadraticBezierTo(desde.dx - 1.3, y + 0.6, desde.dx, y - 1.6)
    ..close();
  canvas.drawPath(gota, _relleno(ColoresNpc.lagrima));
}

/// Un hexágono alargado, como las gemas de la corona.
Path _hexagono(Offset centro, double ancho, double alto) {
  final (x, y, a, h) = (centro.dx, centro.dy, ancho / 2, alto / 2);
  return Path()
    ..moveTo(x, y - h)
    ..lineTo(x + a, y - h * 0.5)
    ..lineTo(x + a, y + h * 0.5)
    ..lineTo(x, y + h)
    ..lineTo(x - a, y + h * 0.5)
    ..lineTo(x - a, y - h * 0.5)
    ..close();
}

/// Una manita azul con tres garritas que apuntan hacia [direccion] (en
/// radianes, 0 a la derecha).
void _manoConGarras(Canvas canvas, Offset centro, double direccion) {
  final garra = Paint()
    ..color = ColoresNpcHelado.contorno
    ..strokeWidth = 2.6
    ..strokeCap = StrokeCap.round;
  final dedo = Paint()
    ..color = ColoresNpcHelado.pielHielo
    ..strokeWidth = 1.2
    ..strokeCap = StrokeCap.round;
  for (final abre in [-0.55, 0.0, 0.55]) {
    final a = direccion + abre;
    final punta = centro + Offset(math.cos(a), math.sin(a)) * 3.6;
    canvas
      ..drawLine(centro, punta, garra)
      ..drawLine(centro, punta, dedo);
  }
  canvas
    ..drawCircle(centro, 2.3, _relleno(ColoresNpcHelado.pielHielo))
    ..drawCircle(centro, 2.3, _linea);
}

/// El rey de hielo: corona dorada altísima de tres picos con gemas rojas
/// hexagonales, cara azul en forma de V con picos metida en una barba
/// blanca enorme como un huevo, cejas blancas esponjadas, ojos grandes,
/// nariz larguísima y túnica azul. Feliz levanta las manos; triste las
/// apoya abajo y llora.
class PintorReyHielo extends CustomPainter {
  const PintorReyHielo({
    required this.feliz,
    this.meneo = 0,
    this.lagrima = 0,
    this.encogido = false,
  });

  final bool feliz;

  /// «Da igual»: se encoge de hombros con las manos abiertas hacia arriba,
  /// las cejas levantadas y la boca recta (cuando el ELO no cambió). Con esto
  /// [meneo] (0 a 1) es cuánto sube los hombros.
  final bool encogido;

  /// De −1 a 1: cuánto se mueven las manos al festejar.
  final double meneo;

  /// De 0 a 1: por dónde va bajando la lágrima cuando está triste.
  final double lagrima;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(
        size.width / tamanoReyHielo.width,
        size.height / tamanoReyHielo.height,
      );

    // La túnica azul que se asoma a los lados de la barba.
    _figura(
      canvas,
      Path()
        ..addRRect(RRect.fromLTRBR(3, 30, 41, 63.5, const Radius.circular(12))),
      ColoresNpcHelado.tunica,
    );

    if (encogido) {
      // Encogido de hombros: las manos a los lados, abiertas hacia arriba.
      final sube = meneo * 1.6;
      final izquierda = Offset(0.5, 36 - sube);
      final derecha = Offset(43.5, 36 - sube);
      _brazo(
        canvas,
        const Offset(7, 42),
        izquierda,
        ColoresNpcHelado.tunica,
        3.2,
      );
      _brazo(
        canvas,
        const Offset(37, 42),
        derecha,
        ColoresNpcHelado.tunica,
        3.2,
      );
      _manoConGarras(canvas, izquierda, -math.pi * 0.62);
      _manoConGarras(canvas, derecha, -math.pi * 0.38);
    }

    // Festejando, los brazos van arriba (detrás de la barba).
    if (feliz) {
      final izquierda = Offset(1.5 + meneo * 1.4, 26);
      final derecha = Offset(42.5 - meneo * 1.4, 26);
      _brazo(
        canvas,
        const Offset(7, 40),
        izquierda,
        ColoresNpcHelado.tunica,
        3.2,
      );
      _brazo(
        canvas,
        const Offset(37, 40),
        derecha,
        ColoresNpcHelado.tunica,
        3.2,
      );
      _manoConGarras(canvas, izquierda, -math.pi * 0.6);
      _manoConGarras(canvas, derecha, -math.pi * 0.4);
    }

    // La barba enorme, como un huevo, con su sombrita abajo.
    final barba = Path()
      ..moveTo(8.5, 20)
      ..cubicTo(0, 38, 4, 63.5, 22, 63.5)
      ..cubicTo(40, 63.5, 44, 38, 35.5, 20)
      ..close();
    canvas
      ..drawPath(barba, _relleno(ColoresNpcHelado.barba))
      ..save()
      ..clipPath(barba)
      ..drawOval(
        const Rect.fromLTWH(4, 52, 36, 18),
        _relleno(ColoresNpcHelado.sombraBarba),
      )
      ..restore()
      ..drawPath(barba, _linea);

    // La cara azul en forma de V, con picos, metida en la barba.
    _figura(
      canvas,
      Path()
        ..moveTo(9, 17.5)
        ..lineTo(35, 17.5)
        ..lineTo(35.5, 28)
        ..lineTo(32, 26.5)
        ..lineTo(31, 32)
        ..lineTo(27.5, 30)
        ..lineTo(22, 36)
        ..lineTo(16.5, 30)
        ..lineTo(13, 32)
        ..lineTo(12, 26.5)
        ..lineTo(8.5, 28)
        ..close(),
      ColoresNpcHelado.pielHielo,
    );

    // La sonrisa (o la boca triste), en la barba debajo de la cara.
    final boca = Path();
    if (encogido) {
      // Una boca recta, un poquito chueca: «ni modo».
      boca
        ..moveTo(15, 38.6)
        ..lineTo(29, 37.6);
    } else if (feliz) {
      boca
        ..moveTo(13.5, 36)
        ..quadraticBezierTo(22, 40.5, 30.5, 36);
    } else {
      boca
        ..moveTo(15, 39.5)
        ..quadraticBezierTo(22, 36, 29, 39.5);
    }
    canvas.drawPath(boca, _linea);

    // Los ojos grandes.
    _ojo(canvas, const Offset(17, 25.5), 3.4, feliz: feliz || encogido);
    _ojo(canvas, const Offset(27, 25.5), 3.4, feliz: feliz || encogido);

    // Las cejas blancas esponjadas: tristes se levantan por dentro.
    for (final (x, lado) in [(16.5, -1.0), (27.5, 1.0)]) {
      // Encogido, las cejas se levantan parejas: «¿y qué?».
      final adentro = encogido ? 19.4 : (feliz ? 21.0 : 19.8);
      final afuera = encogido ? 19.0 : (feliz ? 20.4 : 21.8);
      _figura(
        canvas,
        Path()
          ..moveTo(x - lado * 3.4, adentro)
          ..lineTo(x - lado * 1.6, adentro - 1.6)
          ..lineTo(x, (adentro + afuera) / 2 - 1)
          ..lineTo(x + lado * 1.8, afuera - 1.8)
          ..lineTo(x + lado * 3.6, afuera)
          ..lineTo(x, (adentro + afuera) / 2 + 1)
          ..close(),
        ColoresNpcHelado.barba,
      );
    }

    // La nariz larguísima y puntiaguda, que baja por la barba.
    _figura(
      canvas,
      Path()
        ..moveTo(20.5, 26.5)
        ..lineTo(23.5, 26.5)
        ..quadraticBezierTo(22.8, 41, 19.5, 52)
        ..quadraticBezierTo(20.8, 41, 20.5, 26.5)
        ..close(),
      ColoresNpcHelado.pielHielo,
    );

    // La corona altísima de tres picos (el de en medio el más alto).
    final corona = Path()
      ..moveTo(9.5, 19)
      ..lineTo(10, 3.5)
      ..lineTo(16, 11)
      ..lineTo(22, 0.5)
      ..lineTo(28, 11)
      ..lineTo(34, 3.5)
      ..lineTo(34.5, 19)
      ..close();
    canvas
      ..drawPath(corona, _relleno(ColoresNpcHelado.corona))
      ..save()
      ..clipPath(corona)
      ..drawRect(
        const Rect.fromLTWH(9, 16.5, 26, 2.5),
        _relleno(ColoresNpcHelado.sombraCorona),
      )
      ..restore()
      ..drawPath(corona, _linea);
    for (final (centro, ancho, alto) in [
      (const Offset(22, 12), 4.6, 7.0),
      (const Offset(13.2, 13), 2.8, 4.4),
      (const Offset(30.8, 13), 2.8, 4.4),
    ]) {
      final gema = _hexagono(centro, ancho, alto);
      _figura(canvas, gema, ColoresNpcHelado.gema);
      canvas.drawLine(
        centro + Offset(-ancho * 0.18, -alto * 0.28),
        centro + Offset(-ancho * 0.18, alto * 0.05),
        Paint()
          ..color = ColoresNpcHelado.brilloGema
          ..strokeWidth = ancho * 0.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Triste, las manitas se apoyan abajo, como asomándose.
    if (!feliz && !encogido) {
      _manoConGarras(canvas, const Offset(9, 61), math.pi / 2);
      _manoConGarras(canvas, const Offset(35, 61), math.pi / 2);
      _lagrima(canvas, const Offset(14, 29.5), lagrima);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorReyHielo anterior) =>
      anterior.feliz != feliz ||
      anterior.meneo != meneo ||
      anterior.lagrima != lagrima ||
      anterior.encogido != encogido;
}

/// El pingüino: cuerpo negro como capucha alrededor de una cara y panza
/// blancas, ojos enormes, pico amarillo largo y su cadena dorada con el
/// medallón verde. Feliz aletea con las aletas arriba; triste las baja y
/// llora.
class PintorPinguino extends CustomPainter {
  const PintorPinguino({
    required this.feliz,
    this.aleteo = 0,
    this.lagrima = 0,
    this.encogido = false,
  });

  final bool feliz;

  /// «Da igual»: abre las aletas a los lados, como encogiéndose de hombros.
  /// Con esto [aleteo] (0 a 1) es cuánto las sube.
  final bool encogido;

  /// De −1 a 1: cuánto aletea al festejar.
  final double aleteo;

  /// De 0 a 1: por dónde va bajando la lágrima cuando está triste.
  final double lagrima;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(
        size.width / tamanoPinguino.width,
        size.height / tamanoPinguino.height,
      );

    // Las aletas, detrás del cuerpo.
    final (izquierda, derecha) = encogido
        ? (Offset(0.2, 20 - aleteo * 2), Offset(31.8, 20 - aleteo * 2))
        : feliz
        ? (Offset(0.8, 12 + aleteo * 2.2), Offset(31.2, 12 - aleteo * 2.2))
        : (const Offset(2.2, 33), const Offset(29.8, 33));
    _brazo(
      canvas,
      const Offset(6, 22),
      izquierda,
      ColoresNpcHelado.pinguino,
      4,
    );
    _brazo(canvas, const Offset(26, 22), derecha, ColoresNpcHelado.pinguino, 4);

    // El cuerpo negro, redondo arriba, como una capucha.
    _figura(
      canvas,
      Path()..addRRect(
        RRect.fromLTRBAndCorners(
          3,
          1,
          29,
          39,
          topLeft: const Radius.circular(13),
          topRight: const Radius.circular(13),
          bottomLeft: const Radius.circular(9),
          bottomRight: const Radius.circular(9),
        ),
      ),
      ColoresNpcHelado.pinguino,
    );

    // La cara y la panza blancas, grandes.
    canvas.drawRRect(
      RRect.fromLTRBAndCorners(
        6.5,
        6.5,
        25.5,
        38,
        topLeft: const Radius.circular(9.5),
        topRight: const Radius.circular(9.5),
        bottomLeft: const Radius.circular(7),
        bottomRight: const Radius.circular(7),
      ),
      _relleno(Colors.white),
    );

    // Los ojos enormes, separados, con contorno grueso.
    final mira = feliz || encogido;
    _ojo(canvas, const Offset(11.8, 13), 3.6, feliz: mira, grosor: 1.5);
    _ojo(canvas, const Offset(20.2, 13), 3.6, feliz: mira, grosor: 1.5);

    // El pico largo, que apunta hacia abajo.
    _figura(
      canvas,
      Path()
        ..moveTo(14, 16.8)
        ..lineTo(18, 16.8)
        ..lineTo(16, feliz || encogido ? 23.5 : 24.5)
        ..close(),
      ColoresNpcHelado.pico,
    );

    // La cadena dorada de eslabones y el medallón verde con su ojo.
    final cadena = Paint()
      ..color = ColoresNpcHelado.cadena
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (var i = 0; i <= 8; i++) {
      final t = i / 8;
      // Una curva en U de hombro a hombro.
      final x = 7.5 + 17 * t;
      final y = 21 + math.sin(t * math.pi) * 7;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 2.2, height: 1.6),
        cadena,
      );
    }
    const medallon = Offset(16, 30.5);
    canvas
      ..drawCircle(medallon, 3.9, _relleno(ColoresNpcHelado.cadena))
      ..drawCircle(medallon, 3.9, _linea)
      ..drawCircle(medallon, 2.7, _relleno(ColoresNpcHelado.medallon))
      ..drawOval(
        Rect.fromCenter(center: medallon, width: 3.6, height: 1.8),
        Paint()
          ..color = const Color(0xFF1E6B4E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.6,
      )
      ..drawCircle(medallon, 0.6, _relleno(const Color(0xFF1E6B4E)));

    if (!feliz && !encogido) {
      _lagrima(canvas, const Offset(9.5, 17.5), lagrima);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PintorPinguino anterior) =>
      anterior.feliz != feliz ||
      anterior.aleteo != aleteo ||
      anterior.lagrima != lagrima ||
      anterior.encogido != encogido;
}

/// El rey de hielo y su pingüino en la tarjeta del ELO del Reino Helado:
/// si subió brincan festejando con los brazos arriba; si bajó se quedan
/// cabizbajos, llorando bajo una nubecita.
class NpcsEloHelado extends StatelessWidget {
  const NpcsEloHelado({
    super.key,
    required this.subio,
    required this.tiempo,
    this.igual = false,
  });

  final bool subio;

  /// El ELO no cambió: se encogen de hombros y dicen «Ni fu ni fa».
  final bool igual;

  /// Segundos desde que empezó la animación.
  final double tiempo;

  static const double ancho = 92;
  static const double alto = 80;

  /// Cuánto dura el festejo: brincan cada vez menos hasta quedarse quietos.
  static const double duracionFestejo = 2.2;

  /// Qué tan alto va un brinco en [tiempo] (en píxeles). [fase] desfasa a
  /// cada personaje para que no brinquen al mismo tiempo.
  static double alturaSalto(double tiempo, double fase) {
    final queda = (1 - tiempo / duracionFestejo).clamp(0.0, 1.0);
    return math.sin(tiempo * 9 + fase).abs() * 7 * queda;
  }

  /// De −1 a 1, para menear las manos y las aletas.
  static double meneo(double tiempo, double fase) =>
      math.sin(tiempo * 14 + fase);

  /// Por dónde va la lágrima (0 a 1); se repite.
  static double avanceLagrima(double tiempo, double fase) =>
      (tiempo * 0.9 + fase) % 1;

  /// Cuánto suben los hombros al encogerse (0 a 1): sube y baja despacio.
  static double encogimiento(double tiempo, double fase) =>
      0.5 + 0.5 * math.sin(tiempo * 4 + fase);

  @override
  Widget build(BuildContext context) {
    if (igual) return _daIgual();
    return SizedBox(
      key: Key(subio ? 'npcs-elo-helado-festejan' : 'npcs-elo-helado-tristes'),
      width: ancho,
      height: alto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (!subio)
            Positioned(
              left: 22,
              top: 0,
              child: CustomPaint(
                size: const Size(52, 16),
                painter: PintorNubeTriste(tiempo: tiempo),
              ),
            ),
          Positioned(
            left: 0,
            bottom: subio ? alturaSalto(tiempo, 0) : 0,
            child: Transform.rotate(
              // Cabizbajo: un poquito inclinado.
              angle: subio ? 0 : 0.06,
              child: CustomPaint(
                key: const Key('rey-hielo'),
                size: tamanoReyHielo,
                painter: PintorReyHielo(
                  feliz: subio,
                  meneo: meneo(tiempo, 0),
                  lagrima: avanceLagrima(tiempo, 0),
                ),
              ),
            ),
          ),
          Positioned(
            left: 56,
            bottom: subio ? alturaSalto(tiempo, 1.3) : 0,
            child: Transform.rotate(
              angle: subio ? 0 : -0.06,
              child: CustomPaint(
                key: const Key('pinguino'),
                size: tamanoPinguino,
                painter: PintorPinguino(
                  feliz: subio,
                  aleteo: meneo(tiempo, 1.3),
                  lagrima: avanceLagrima(tiempo, 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Encogidos de hombros, con el globito «Ni fu ni fa» arriba.
  Widget _daIgual() {
    return SizedBox(
      key: const Key('npcs-elo-helado-da-igual'),
      width: ancho,
      height: alto,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(left: 34, top: 0, child: GloboDaIgual()),
          Positioned(
            left: 0,
            bottom: 0,
            child: CustomPaint(
              key: const Key('rey-hielo'),
              size: tamanoReyHielo,
              painter: PintorReyHielo(
                feliz: false,
                encogido: true,
                meneo: encogimiento(tiempo, 0),
              ),
            ),
          ),
          Positioned(
            left: 56,
            bottom: 0,
            child: CustomPaint(
              key: const Key('pinguino'),
              size: tamanoPinguino,
              painter: PintorPinguino(
                feliz: false,
                encogido: true,
                aleteo: encogimiento(tiempo, 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El globito de diálogo de los personajes cuando el ELO no cambió.
class GloboDaIgual extends StatelessWidget {
  const GloboDaIgual({super.key});

  static const String texto = 'Ni fu ni fa';

  /// Lo más ancho que puede ser.
  static const double anchoMaximo = 62;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      key: const Key('globo-da-igual'),
      painter: const _PintorGlobo(),
      // Nunca más ancho que esto, para no tapar el texto de la tarjeta: si no
      // cabe, la letra se achica.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: anchoMaximo),
        child: const Padding(
          padding: EdgeInsets.fromLTRB(7, 3, 7, 7),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              texto,
              maxLines: 1,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
                color: Color(0xFF5A4A2A),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El globo blanco con su colita abajo a la izquierda.
class _PintorGlobo extends CustomPainter {
  const _PintorGlobo();

  @override
  void paint(Canvas canvas, Size size) {
    final cuerpo = RRect.fromLTRBR(
      0,
      0,
      size.width,
      size.height - 4,
      const Radius.circular(8),
    );
    final globo = Path()
      ..addRRect(cuerpo)
      ..moveTo(8, size.height - 5)
      ..lineTo(6, size.height)
      ..lineTo(14, size.height - 5)
      ..close();
    canvas
      ..drawShadow(globo, const Color(0x55000000), 2, false)
      ..drawPath(globo, Paint()..color = Colors.white)
      ..drawPath(
        globo,
        Paint()
          ..color = const Color(0xFFCFC6B4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(_PintorGlobo anterior) => false;
}
