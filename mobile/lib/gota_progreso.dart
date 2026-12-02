import 'package:flutter/material.dart';
import 'package:brilliant_mobile/copo_progreso.dart';
import 'package:brilliant_mobile/tema_mapa.dart';

/// El charco de slime del Reino de Slime donde se ven los 6 números
/// iniciales: 6 gotas cuelgan del charco y cada una se llena de arriba hacia
/// abajo con su color al colocar un número. Hace lo mismo que la rueda.
class GotaProgresoIniciales extends StatelessWidget {
  const GotaProgresoIniciales({super.key, required this.cantidad});

  final int cantidad;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const Key('initial-progress'),
      label: '$cantidad de 6 números iniciales colocados',
      child: SizedBox.square(
        dimension: 64,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: cantidad.toDouble()),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, valor, _) => CustomPaint(
                key: const Key('gota-progreso'),
                size: const Size.square(64),
                painter: PintorGotaProgreso(valor),
              ),
            ),
            // La cuenta va en el charco de arriba.
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '$cantidad/6',
                key: const Key('initial-progress-count'),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: ColoresSlime.contorno,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PintorGotaProgreso extends CustomPainter {
  PintorGotaProgreso(this.avance);

  /// Números colocados; puede tener decimales durante la animación.
  final double avance;

  /// Dónde cuelga cada gota, de izquierda a derecha, en fracción del ancho.
  static const List<double> posiciones = [0.14, 0.29, 0.43, 0.57, 0.71, 0.86];

  /// Qué tan larga es cada gota, en fracción de lo que cabe debajo del
  /// charco: unas más estiradas que otras, como slime de verdad.
  static const List<double> largos = [0.6, 0.9, 0.7, 1, 0.65, 0.85];

  /// Dónde termina el charco y empiezan las gotas (fracción del alto).
  static const double bordeCharco = 0.36;

  @override
  void paint(Canvas canvas, Size size) {
    final llenos = llenadoBrazos(avance);
    final contorno = Paint()
      ..color = ColoresSlime.contorno
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round;
    final espacio = size.height * (0.97 - bordeCharco);

    // Primero las gotas, para que el charco tape donde nacen.
    for (var i = 0; i < 6; i++) {
      final x = size.width * posiciones[i];
      final largo = espacio * largos[i];
      final completa = gota(size, x, largo);
      canvas.drawPath(completa, Paint()..color = ColoresSlime.vacio);
      if (llenos[i] > 0) {
        // Se llena desde el charco hacia la punta.
        canvas
          ..save()
          ..clipRect(
            Rect.fromLTRB(
              0,
              0,
              size.width,
              size.height * bordeCharco +
                  (largo + size.width * 0.06) * llenos[i],
            ),
          )
          ..drawPath(completa, Paint()..color = coloresBrazosCopo[i])
          ..restore();
      }
      canvas.drawPath(completa, contorno);
    }

    // El charco de slime arriba, con su orilla ondulada.
    final charco = charcoDeArriba(size);
    canvas
      ..drawPath(charco, Paint()..color = ColoresSlime.baba)
      ..drawPath(charco, contorno)
      ..drawLine(
        Offset(size.width * 0.18, size.height * 0.1),
        Offset(size.width * 0.32, size.height * 0.07),
        Paint()
          ..color = const Color(0xCCFFFFFF)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
  }

  /// Una gota que cuelga en [x]: un hilo que baja desde el charco y termina
  /// en una bolita redonda.
  static Path gota(Size size, double x, double largo) {
    final arriba = size.height * bordeCharco - 2;
    final radio = size.width * 0.06;
    final abajo = arriba + largo;
    return Path()
      ..moveTo(x - radio * 0.75, arriba)
      ..quadraticBezierTo(
        x - radio * 0.35,
        (arriba + abajo) / 2,
        x - radio,
        abajo - radio,
      )
      ..arcToPoint(
        Offset(x + radio, abajo - radio),
        radius: Radius.circular(radio),
        clockwise: false,
      )
      ..quadraticBezierTo(
        x + radio * 0.35,
        (arriba + abajo) / 2,
        x + radio * 0.75,
        arriba,
      )
      ..close();
  }

  /// El charco de arriba: plano por encima y con la orilla de abajo ondulada.
  static Path charcoDeArriba(Size size) {
    final orilla = size.height * bordeCharco;
    final camino = Path()
      ..moveTo(size.width * 0.04, size.height * 0.18)
      ..quadraticBezierTo(
        size.width * 0.04,
        0,
        size.width * 0.2,
        size.height * 0.02,
      )
      ..lineTo(size.width * 0.8, size.height * 0.02)
      ..quadraticBezierTo(
        size.width * 0.96,
        0,
        size.width * 0.96,
        size.height * 0.18,
      )
      ..lineTo(size.width * 0.96, orilla - 3);
    // Ondas redondas de derecha a izquierda: el slime se abomba hacia abajo
    // justo donde cuelga cada gota.
    for (var i = 5; i >= 0; i--) {
      final x = size.width * posiciones[i];
      final mitad = size.width * 0.072;
      camino.cubicTo(
        x + mitad * 0.6,
        orilla - 3,
        x + mitad * 0.55,
        orilla + 3,
        x,
        orilla + 3,
      );
      camino.cubicTo(
        x - mitad * 0.55,
        orilla + 3,
        x - mitad * 0.6,
        orilla - 3,
        x - mitad,
        orilla - 3,
      );
    }
    return camino
      ..lineTo(size.width * 0.04, orilla - 3)
      ..close();
  }

  @override
  bool shouldRepaint(PintorGotaProgreso anterior) => anterior.avance != avance;
}
