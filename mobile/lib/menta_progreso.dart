import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:brilliant_mobile/copo_progreso.dart';
import 'package:brilliant_mobile/tema_mapa.dart';

/// El dulce de menta del Reino Dulce donde se ven los 6 números iniciales:
/// un disco blanco con 6 franjas en espiral que se pintan con su color al
/// colocar cada número, con su envoltura torcida a los lados. Hace lo mismo
/// que la rueda de los otros mapas.
class MentaProgresoIniciales extends StatelessWidget {
  const MentaProgresoIniciales({super.key, required this.cantidad});

  final int cantidad;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const Key('initial-progress'),
      label: '$cantidad de 6 números iniciales colocados',
      child: SizedBox.square(
        dimension: 64,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: cantidad.toDouble()),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, valor, _) => CustomPaint(
                key: const Key('menta-progreso'),
                size: const Size.square(64),
                painter: PintorMentaProgreso(valor),
              ),
            ),
            Text(
              '$cantidad/6',
              key: const Key('initial-progress-count'),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: ColoresDulce.menta,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PintorMentaProgreso extends CustomPainter {
  PintorMentaProgreso(this.avance);

  /// Números colocados; puede tener decimales durante la animación.
  final double avance;

  /// Qué tanto del radio ocupa el dulce (el resto es la envoltura).
  static const double proporcionRadio = 0.34;

  /// Dónde empiezan las franjas (el centro blanco, donde va la cuenta).
  static const double centroBlanco = 0.42;

  /// Cuánto se tuerce cada franja de adentro hacia afuera, en radianes.
  static const double giroEspiral = 0.9;

  /// Lo ancho de cada franja, en radianes (la otra mitad queda blanca).
  static const double anchoFranja = math.pi / 6;

  /// Dónde empieza cada franja: la primera arriba y luego en el sentido del
  /// reloj, una cada sexto de vuelta.
  static double anguloFranja(int indice) => -math.pi / 2 + indice * math.pi / 3;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final radio = size.width * proporcionRadio;
    final llenos = llenadoBrazos(avance);
    final contorno = Paint()
      ..color = ColoresDulce.menta
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round;

    // La envoltura torcida, a los lados.
    for (final lado in [-1.0, 1.0]) {
      final envoltura = Path()
        ..moveTo(centro.dx + lado * radio * 0.85, centro.dy)
        ..lineTo(centro.dx + lado * radio * 1.45, centro.dy - radio * 0.55)
        ..quadraticBezierTo(
          centro.dx + lado * radio * 1.3,
          centro.dy,
          centro.dx + lado * radio * 1.45,
          centro.dy + radio * 0.55,
        )
        ..close();
      canvas
        ..drawPath(envoltura, Paint()..color = const Color(0xCCFFE4EF))
        ..drawPath(envoltura, contorno);
    }

    // El disco blanco.
    canvas.drawCircle(centro, radio, Paint()..color = Colors.white);

    // Las franjas: rosita las que faltan y de color las que ya se pintaron.
    for (var i = 0; i < 6; i++) {
      canvas.drawPath(
        franja(centro, radio, i, 1),
        Paint()..color = ColoresDulce.vacio,
      );
      if (llenos[i] > 0) {
        canvas.drawPath(
          franja(centro, radio, i, llenos[i]),
          Paint()..color = coloresBrazosCopo[i],
        );
      }
    }

    // El centro blanco donde va la cuenta, el borde y un brillito.
    canvas
      ..drawCircle(centro, radio * centroBlanco, Paint()..color = Colors.white)
      ..drawCircle(centro, radio, contorno)
      ..drawArc(
        Rect.fromCircle(center: centro, radius: radio * 0.82),
        3.6,
        0.7,
        false,
        Paint()
          ..color = const Color(0xCCFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
  }

  /// La franja [indice] en espiral, pintada desde el centro blanco hasta
  /// [fraccion] del camino al borde.
  static Path franja(Offset centro, double radio, int indice, double fraccion) {
    final inicio = radio * centroBlanco;
    final fin = inicio + (radio - inicio) * fraccion.clamp(0.0, 1.0);
    final angulo = anguloFranja(indice);
    Offset punto(double r, double a) {
      final giro = giroEspiral * (r - inicio) / (radio - inicio);
      return centro + Offset(math.cos(a + giro), math.sin(a + giro)) * r;
    }

    const pasos = 8;
    final camino = Path();
    // Por un lado de la franja hacia afuera...
    for (var p = 0; p <= pasos; p++) {
      final r = inicio + (fin - inicio) * p / pasos;
      final q = punto(r, angulo);
      p == 0 ? camino.moveTo(q.dx, q.dy) : camino.lineTo(q.dx, q.dy);
    }
    // ...y por el otro de regreso al centro.
    for (var p = pasos; p >= 0; p--) {
      final r = inicio + (fin - inicio) * p / pasos;
      final q = punto(r, angulo + anchoFranja);
      camino.lineTo(q.dx, q.dy);
    }
    return camino..close();
  }

  @override
  bool shouldRepaint(PintorMentaProgreso anterior) => anterior.avance != avance;
}
