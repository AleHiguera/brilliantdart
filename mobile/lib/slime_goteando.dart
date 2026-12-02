import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/goteo_slime.dart';
import 'package:brilliant_mobile/tema_mapa.dart';

/// Slime que cuelga desde arriba, se estira y gotea, de adorno. Empieza
/// debajo de la barra de arriba para que se vea colgar. Los toques pasan a
/// través. Con «reducir movimiento» (o en las pruebas) se queda quieto.
class SlimeGoteando extends StatefulWidget {
  const SlimeGoteando({super.key, this.cantidad = 9});

  final int cantidad;

  @override
  State<SlimeGoteando> createState() => _SlimeGoteandoState();
}

class _SlimeGoteandoState extends State<SlimeGoteando>
    with SingleTickerProviderStateMixin {
  late final GoteoSlime _goteo = GoteoSlime(cantidad: widget.cantidad);
  late final Ticker _reloj = createTicker(_avanzar);
  Duration _anterior = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final quieto =
        !Decoraciones.animadas ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (quieto && _reloj.isActive) {
      _reloj.stop();
    } else if (!quieto && !_reloj.isActive) {
      _anterior = Duration.zero;
      _reloj.start();
    }
  }

  void _avanzar(Duration transcurrido) {
    final segundos =
        (transcurrido - _anterior).inMicroseconds /
        Duration.microsecondsPerSecond;
    _anterior = transcurrido;
    setState(() => _goteo.avanzar(segundos));
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arriba =
        (MediaQuery.maybePaddingOf(context)?.top ?? 0) + kToolbarHeight;
    return IgnorePointer(
      child: Padding(
        padding: EdgeInsets.only(top: arriba),
        child: RepaintBoundary(
          child: CustomPaint(
            key: const Key('slime'),
            size: Size.infinite,
            painter: PintorSlime(_goteo.hilos, version: _anterior),
          ),
        ),
      ),
    );
  }
}

/// Dibuja cada hilo de slime con su gota en la punta (que engorda mientras
/// se estira) y las gotas que van cayendo, con un brillito.
class PintorSlime extends CustomPainter {
  PintorSlime(this.hilos, {this.version = Duration.zero});

  final List<HiloSlime> hilos;

  /// Cambia en cada cuadro para que se vuelva a pintar.
  final Duration version;

  static final Paint _baba = Paint()
    ..color = ColoresSlime.baba.withValues(alpha: 0.92);
  static final Paint _orilla = Paint()
    ..color = ColoresSlime.contorno.withValues(alpha: 0.55)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  static final Paint _brillo = Paint()
    ..color = const Color(0xCCFFFFFF)
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 1.2;

  @override
  void paint(Canvas canvas, Size size) {
    for (final hilo in hilos) {
      final x = hilo.x * size.width;
      final g = hilo.grosor;

      // El hilo, un poco más gordo arriba, y la gota de la punta.
      final punta = Offset(x, hilo.largo * size.height);
      final radioPunta = g * (0.5 + 0.7 * hilo.estirado);
      final hiloCamino = Path()
        ..moveTo(x - g * 0.9, 0)
        ..quadraticBezierTo(x - g * 0.25, punta.dy * 0.5, x - g * 0.3, punta.dy)
        ..lineTo(x + g * 0.3, punta.dy)
        ..quadraticBezierTo(x + g * 0.25, punta.dy * 0.5, x + g * 0.9, 0)
        ..close();
      canvas
        ..drawPath(hiloCamino, _baba)
        ..drawCircle(punta, radioPunta, _baba)
        ..drawCircle(punta, radioPunta, _orilla)
        ..drawLine(
          punta + Offset(-radioPunta * 0.4, -radioPunta * 0.3),
          punta + Offset(-radioPunta * 0.15, -radioPunta * 0.55),
          _brillo,
        );

      // La gota que va cayendo: alargada como lágrima.
      if (hilo.gota case final gota?) {
        final centro = Offset(x, gota.y * size.height);
        final lagrima = Path()
          ..moveTo(centro.dx, centro.dy - g * 1.8)
          ..quadraticBezierTo(
            centro.dx + g * 1.1,
            centro.dy,
            centro.dx,
            centro.dy + g,
          )
          ..quadraticBezierTo(
            centro.dx - g * 1.1,
            centro.dy,
            centro.dx,
            centro.dy - g * 1.8,
          )
          ..close();
        canvas
          ..drawPath(lagrima, _baba)
          ..drawPath(lagrima, _orilla);
      }
    }
  }

  @override
  bool shouldRepaint(PintorSlime anterior) =>
      anterior.version != version || anterior.hilos != hilos;
}
