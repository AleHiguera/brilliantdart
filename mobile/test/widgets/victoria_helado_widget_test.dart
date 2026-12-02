// Prueba de widgets: en el Reino Helado, al ganar la partida, después de la
// animación del ELO el rey de hielo y su pingüino levantan la copa.

import 'package:brilliant_mobile/celebracion_elo.dart';
import 'package:brilliant_mobile/datos_sala.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/npcs_elo_helado.dart';
import 'package:brilliant_mobile/panel_fin_compartido.dart';
import 'package:brilliant_mobile/tema_mapa.dart';
import 'package:brilliant_mobile/victoria_helado.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ResultadoEloJugador gane = (
  lugar: 1,
  antes: 1000,
  cambio: 16,
  despues: 1016,
);
const ResultadoEloJugador perdi = (
  lugar: 2,
  antes: 1000,
  cambio: -16,
  despues: 984,
);

Future<void> fin(
  WidgetTester tester, {
  TemaMapa? tema = TemaMapa.reinoHelado,
  List<String> ganadores = const ['ana'],
  Map<String, ResultadoEloJugador> elo = const {'ana': gane, 'luis': perdi},
  bool reducirMovimiento = false,
}) {
  final panel = PanelFinCompartido(
    ganadores: ganadores,
    usuario: 'ana',
    puntos: const {'ana': 26, 'luis': 14},
    jugadores: const ['ana', 'luis'],
    meta: 26,
    onVolver: () {},
    resultadosElo: elo,
  );
  return tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reducirMovimiento),
        child: Scaffold(
          body: SingleChildScrollView(
            child: tema == null
                ? panel
                : AlcanceTemaMapa(tema: tema, child: panel),
          ),
        ),
      ),
    ),
  );
}

Future<void> pasar(WidgetTester tester, int milisegundos) async {
  for (var t = 0; t < milisegundos; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

final Finder victoria = find.byKey(const Key('victoria-helado'));

void main() {
  group('Widgets: la copa del Reino Helado', () {
    setUp(() => Decoraciones.animadas = true);
    tearDown(() => Decoraciones.animadas = false);

    testWidgets('No sale mientras se anima el ELO', (tester) async {
      await fin(tester);
      expect(victoria, findsNothing);
      expect(
        find.byKey(const Key('victoria-helado-esperando')),
        findsOneWidget,
      );

      await pasar(tester, 2000);
      expect(victoria, findsNothing);
    });

    testWidgets('Al terminar el ELO, salen los dos con la copa', (
      tester,
    ) async {
      await fin(tester);
      await pasar(tester, CelebracionElo.duracionTotal.inMilliseconds + 700);

      expect(victoria, findsOneWidget);
      for (final clave in [
        'rey-hielo-copa',
        'pinguino-copa',
        'copa-victoria',
      ]) {
        expect(
          find.descendant(of: victoria, matching: find.byKey(Key(clave))),
          findsOneWidget,
          reason: clave,
        );
      }
      expect(find.text('¡Victoria!'), findsOneWidget);
      expect(find.text('La copa del Reino Helado es tuya'), findsOneWidget);
    });

    testWidgets('Los dos están felices, festejando', (tester) async {
      await fin(tester);
      await pasar(tester, 3000);

      final rey =
          tester
                  .widget<CustomPaint>(find.byKey(const Key('rey-hielo-copa')))
                  .painter!
              as PintorReyHielo;
      final pinguino =
          tester
                  .widget<CustomPaint>(find.byKey(const Key('pinguino-copa')))
                  .painter!
              as PintorPinguino;
      expect(rey.feliz, isTrue);
      expect(pinguino.feliz, isTrue);
    });

    testWidgets('Sale después de la tarjeta del ELO y antes de la tabla', (
      tester,
    ) async {
      await fin(tester);
      await pasar(tester, 3500);

      final elo = tester.getBottomLeft(
        find.byKey(const Key('celebracion-elo')),
      );
      final copa = tester.getTopLeft(victoria);
      expect(copa.dy, greaterThanOrEqualTo(elo.dy));
      expect(
        tester.getBottomLeft(victoria).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.text('@luis')).dy),
      );
    });

    testWidgets('La copa sube y baja, y al final se quedan quietos', (
      tester,
    ) async {
      await fin(tester);
      double alturaCopa() => tester
          .widget<Positioned>(
            find
                .ancestor(
                  of: find.byKey(const Key('copa-victoria')),
                  matching: find.byType(Positioned),
                )
                .first,
          )
          .top!;

      await pasar(tester, 2900);
      final alturas = <double>{};
      for (var i = 0; i < 6; i++) {
        alturas.add(alturaCopa());
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(alturas.length, greaterThan(1));

      await pasar(tester, 5000);
      expect(alturaCopa(), 8.5);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('Si empaté en primer lugar, se comparte la copa', (
      tester,
    ) async {
      await fin(tester, ganadores: const ['ana', 'luis']);
      await pasar(tester, 3500);

      expect(find.text('Compartes la copa del Reino Helado'), findsOneWidget);
    });

    testWidgets('Si no gané, no hay copa', (tester) async {
      await fin(tester, ganadores: const ['luis']);
      await pasar(tester, 5000);

      expect(victoria, findsNothing);
      expect(find.byKey(const Key('victoria-helado-panel')), findsNothing);
    });

    testWidgets('En los otros mapas no hay copa', (tester) async {
      for (final tema in <TemaMapa?>[
        null,
        TemaMapa.reinoDelFuego,
        TemaMapa.reinoDulce,
        TemaMapa.reinoSlime,
      ]) {
        await fin(tester, tema: tema);
        await pasar(tester, 3500);
        expect(victoria, findsNothing, reason: tema?.nombre ?? 'sin tema');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('Sin animación del ELO, la copa sale enseguida', (
      tester,
    ) async {
      await fin(tester, elo: const {});
      await pasar(tester, 700);

      expect(victoria, findsOneWidget);
    });

    testWidgets('Con «reducir movimiento» sale directo, ya quieta', (
      tester,
    ) async {
      await fin(tester, reducirMovimiento: true);

      expect(victoria, findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('Ocupa todo el ancho, como las demás tarjetas', (tester) async {
      await fin(tester, reducirMovimiento: true);

      expect(
        tester.getSize(victoria).width,
        tester.getSize(find.byKey(const Key('celebracion-elo'))).width,
      );
    });
  });

  group('Unitarias: tiempos y dibujo de la copa', () {
    test('No se ve antes de la espera y crece hasta verse completa', () {
      expect(VictoriaHelado.aparicion(1, 2.25), 0);
      expect(VictoriaHelado.aparicion(2.25, 2.25), 0);
      expect(VictoriaHelado.aparicion(2.5, 2.25), closeTo(0.5, 1e-9));
      expect(
        VictoriaHelado.aparicion(2.25 + VictoriaHelado.segundosAparicion, 2.25),
        1,
      );
      expect(VictoriaHelado.aparicion(99, 2.25), 1);
    });

    test('La copa sube como mucho 5 píxeles y al final baja a su lugar', () {
      for (var t = 0.0; t < 5; t += 0.01) {
        expect(VictoriaHelado.alzada(t), inInclusiveRange(0, 5));
      }
      expect(VictoriaHelado.alzada(VictoriaHelado.segundosFestejo), 0);
      final alPrincipio = [
        for (var t = 0.0; t < 0.6; t += 0.02) VictoriaHelado.alzada(t),
      ];
      expect(alPrincipio.reduce((a, b) => a > b ? a : b), greaterThan(2));
    });

    test('Los destellos titilan entre 0.3 y 1 de su tamaño', () {
      for (var t = 0.0; t < 3; t += 0.05) {
        for (var i = 0; i < PintorDestellos.lugares.length; i++) {
          expect(PintorDestellos.tamano(t, i), inInclusiveRange(0.3, 1));
        }
      }
      expect(
        const PintorDestellos(
          tiempo: 1,
        ).shouldRepaint(const PintorDestellos(tiempo: 1.1)),
        isTrue,
      );
      expect(const PintorCopa().shouldRepaint(const PintorCopa()), isFalse);
    });

    testWidgets('La copa y los destellos se dibujan sin errores', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              CustomPaint(size: tamanoCopa, painter: PintorCopa()),
              CustomPaint(size: Size(72, 84), painter: PintorCopa()),
              CustomPaint(
                size: Size(100, 80),
                painter: PintorDestellos(tiempo: 0.7),
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
