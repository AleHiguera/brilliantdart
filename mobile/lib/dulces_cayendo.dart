import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/dulces.dart';

/// Dulcecitos cayendo y girando, de adorno. Los toques pasan a través de
/// ellos. Con «reducir movimiento» (o en las pruebas) se quedan quietos.
class DulcesCayendo extends StatefulWidget {
  const DulcesCayendo({super.key, this.cantidad = 18});

  final int cantidad;

  @override
  State<DulcesCayendo> createState() => _DulcesCayendoState();
}

class _DulcesCayendoState extends State<DulcesCayendo>
    with SingleTickerProviderStateMixin {
  late final Dulces _dulces = Dulces(cantidad: widget.cantidad);
  late final Ticker _reloj = createTicker(_avanzar);
  Duration _anterior = Duration.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final quietos =
        !Decoraciones.animadas ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (quietos && _reloj.isActive) {
      _reloj.stop();
    } else if (!quietos && !_reloj.isActive) {
      _anterior = Duration.zero;
      _reloj.start();
    }
  }

  void _avanzar(Duration transcurrido) {
    final segundos =
        (transcurrido - _anterior).inMicroseconds /
        Duration.microsecondsPerSecond;
    _anterior = transcurrido;
    setState(() => _dulces.avanzar(segundos));
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          key: const Key('dulces'),
          size: Size.infinite,
          painter: PintorDulces(_dulces.dulces, version: _anterior),
        ),
      ),
    );
  }
}

/// Dibuja cada dulce girado: caramelos envueltos, paletitas y grageas, con un
/// contorno suave y un brillito.
class PintorDulces extends CustomPainter {
  PintorDulces(this.dulces, {this.version = Duration.zero});

  final List<Dulce> dulces;

  /// Cambia en cada cuadro para que se vuelva a pintar.
  final Duration version;

  static final Paint _contorno = Paint()
    ..color = const Color(0x99A0407A)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  static final Paint _brillo = Paint()
    ..color = const Color(0xCCFFFFFF)
    ..strokeWidth = 1.2
    ..strokeCap = StrokeCap.round;

  /// La espiral de la paleta: como el brillo, pero en trazo. Va aparte para
  /// no cambiarle el estilo a [_brillo], que comparten todos los dulces.
  static final Paint _espiral = Paint()
    ..color = const Color(0xCCFFFFFF)
    ..strokeWidth = 1.2
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    for (final dulce in dulces) {
      final relleno = Paint()..color = Color(Dulces.colores[dulce.color]);
      final t = dulce.tamano;
      canvas
        ..save()
        ..translate(dulce.x * size.width, dulce.y * size.height)
        ..rotate(dulce.giro);
      switch (dulce.tipo) {
        case TipoDulce.caramelo:
          // Las puntas torcidas de la envoltura y el caramelo en medio.
          for (final lado in [-1.0, 1.0]) {
            final punta = Path()
              ..moveTo(lado * t * 0.45, 0)
              ..lineTo(lado * t * 0.95, -t * 0.32)
              ..lineTo(lado * t * 0.95, t * 0.32)
              ..close();
            canvas
              ..drawPath(punta, relleno)
              ..drawPath(punta, _contorno);
          }
          final cuerpo = Rect.fromCenter(
            center: Offset.zero,
            width: t * 0.95,
            height: t * 0.65,
          );
          canvas
            ..drawOval(cuerpo, relleno)
            ..drawOval(cuerpo, _contorno)
            ..drawLine(
              Offset(-t * 0.2, -t * 0.12),
              Offset(0, -t * 0.18),
              _brillo,
            );
        case TipoDulce.paleta:
          canvas.drawLine(
            Offset(0, t * 0.4),
            Offset(0, t * 1.1),
            Paint()
              ..color = Colors.white
              ..strokeWidth = 1.6
              ..strokeCap = StrokeCap.round,
          );
          canvas
            ..drawCircle(Offset.zero, t * 0.48, relleno)
            ..drawCircle(Offset.zero, t * 0.48, _contorno)
            // La espiral de la paleta.
            ..drawArc(
              Rect.fromCircle(center: Offset.zero, radius: t * 0.28),
              0,
              4.4,
              false,
              _espiral,
            );
        case TipoDulce.gragea:
          final gragea = RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: t, height: t * 0.42),
            Radius.circular(t * 0.21),
          );
          canvas
            ..drawRRect(gragea, relleno)
            ..drawRRect(gragea, _contorno)
            ..drawLine(
              Offset(-t * 0.25, -t * 0.06),
              Offset(t * 0.1, -t * 0.06),
              _brillo,
            );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PintorDulces anterior) =>
      anterior.version != version || anterior.dulces != dulces;
}
