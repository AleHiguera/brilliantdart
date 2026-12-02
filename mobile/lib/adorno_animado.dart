import 'package:flutter/widgets.dart';
import 'package:flutter/scheduler.dart';
import 'package:brilliant_mobile/decoraciones.dart';

/// Lo que comparten los adornos que se mueven detrás del tablero (nieve,
/// brasas, dulces, slime): un reloj que avanza la animación en cada cuadro y
/// que se detiene con «reducir movimiento» (o en las pruebas), donde el
/// adorno se queda quieto en su lugar.
abstract class EstadoAdornoAnimado<T extends StatefulWidget> extends State<T>
    with SingleTickerProviderStateMixin<T> {
  late final Ticker _reloj = createTicker(_avanzar);
  Duration _anterior = Duration.zero;

  /// Cambia en cada cuadro; se le pasa al pintor para que vuelva a pintar.
  Duration get version => _anterior;

  /// Mueve la animación [segundos] hacia adelante.
  void avanzar(double segundos);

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
    setState(() => avanzar(segundos));
  }

  @override
  void dispose() {
    _reloj.dispose();
    super.dispose();
  }
}
