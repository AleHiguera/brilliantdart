// Prueba de widgets: la base que comparten los adornos que se mueven detrás
// del tablero (nieve, brasas, dulces, slime): avanza con el tiempo, se queda
// quieta con «reducir movimiento» y suelta su reloj al quitarse.

import 'package:brilliant_mobile/adorno_animado.dart';
import 'package:brilliant_mobile/chispas_subiendo.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/dulces_cayendo.dart';
import 'package:brilliant_mobile/nieve_cayendo.dart';
import 'package:brilliant_mobile/slime_goteando.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Un adorno de prueba que solo suma los segundos que le llegan.
class _AdornoDePrueba extends StatefulWidget {
  const _AdornoDePrueba();

  @override
  State<_AdornoDePrueba> createState() => _EstadoAdornoDePrueba();
}

class _EstadoAdornoDePrueba extends EstadoAdornoAnimado<_AdornoDePrueba> {
  double total = 0;
  int veces = 0;

  @override
  void avanzar(double segundos) {
    total += segundos;
    veces++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  group('Widgets: adornos animados', () {
    setUp(() => Decoraciones.animadas = true);
    tearDown(() => Decoraciones.animadas = false);

    Future<void> poner(WidgetTester tester, {bool reducirMovimiento = false}) =>
        tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reducirMovimiento),
            child: const _AdornoDePrueba(),
          ),
        );

    _EstadoAdornoDePrueba estado(WidgetTester tester) =>
        tester.state<_EstadoAdornoDePrueba>(find.byType(_AdornoDePrueba));

    testWidgets('Avanza lo que pasa entre cuadros', (tester) async {
      await poner(tester);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 250));

      expect(estado(tester).total, closeTo(0.35, 1e-6));
      expect(estado(tester).version, isNot(Duration.zero));
    });

    testWidgets('Con «reducir movimiento» no avanza', (tester) async {
      await poner(tester, reducirMovimiento: true);
      await tester.pump(const Duration(seconds: 1));

      expect(estado(tester).veces, 0);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('Sin decoraciones animadas no avanza', (tester) async {
      Decoraciones.animadas = false;
      await poner(tester);
      await tester.pump(const Duration(seconds: 1));

      expect(estado(tester).veces, 0);
    });

    testWidgets('Se detiene y vuelve a andar si cambia la preferencia', (
      tester,
    ) async {
      await poner(tester);
      await tester.pump(const Duration(milliseconds: 100));
      await poner(tester, reducirMovimiento: true);
      final veces = estado(tester).veces;
      await tester.pump(const Duration(seconds: 1));
      expect(estado(tester).veces, veces);

      await poner(tester);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(estado(tester).veces, greaterThan(veces));
      // Al volver no da un salto por el tiempo que estuvo quieto.
      expect(estado(tester).total, lessThan(0.5));
    });

    testWidgets('Al quitarlo suelta su reloj', (tester) async {
      await poner(tester);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox());

      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('Nieve, brasas, dulces y slime usan esta base', (tester) async {
      for (final adorno in const <Widget>[
        NieveCayendo(),
        ChispasSubiendo(),
        DulcesCayendo(),
        SlimeGoteando(),
      ]) {
        await tester.pumpWidget(MaterialApp(home: adorno));
        final estado = tester.state(find.byWidget(adorno));
        expect(estado, isA<EstadoAdornoAnimado>());
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpWidget(const SizedBox());
        expect(tester.binding.transientCallbackCount, 0);
      }
    });
  });
}
