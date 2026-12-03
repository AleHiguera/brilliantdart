// Prueba de widgets: en el Reino de Slime, la princesa de slime festeja al
// ganar ELO, se aplasta triste al perder, se encoge de hombros si no cambia
// y, al ganar la partida, alza la copa con su bracito.

import 'dart:ui' as ui;

import 'package:brilliant_mobile/celebracion_elo.dart';
import 'package:brilliant_mobile/datos_sala.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/npc_elo_slime.dart';
import 'package:brilliant_mobile/panel_fin_compartido.dart';
import 'package:brilliant_mobile/tema_mapa.dart';
import 'package:brilliant_mobile/victoria_copa.dart';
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
  antes: 40,
  cambio: -8,
  despues: 32,
);
const ResultadoEloJugador igual = (
  lugar: 1,
  antes: 500,
  cambio: 0,
  despues: 500,
);

Future<void> tarjeta(
  WidgetTester tester,
  ResultadoEloJugador resultado, {
  bool reducirMovimiento = false,
}) => tester.pumpWidget(
  MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reducirMovimiento),
      child: Scaffold(
        body: Center(
          child: AlcanceTemaMapa(
            tema: TemaMapa.reinoSlime,
            child: CelebracionElo(resultado: resultado),
          ),
        ),
      ),
    ),
  ),
);

Future<void> fin(
  WidgetTester tester, {
  List<String> ganadores = const ['ana'],
  bool reducirMovimiento = false,
}) => tester.pumpWidget(
  MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reducirMovimiento),
      child: Scaffold(
        body: SingleChildScrollView(
          child: AlcanceTemaMapa(
            tema: TemaMapa.reinoSlime,
            child: PanelFinCompartido(
              ganadores: ganadores,
              usuario: 'ana',
              puntos: const {'ana': 26, 'luis': 14},
              jugadores: const ['ana', 'luis'],
              meta: 26,
              onVolver: () {},
              resultadosElo: const {'ana': gane},
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<void> pasar(WidgetTester tester, int milisegundos) async {
  for (var t = 0; t < milisegundos; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

PintorPrincesaSlime princesa(
  WidgetTester tester, [
  String clave = 'princesa-slime',
]) =>
    tester.widget<CustomPaint>(find.byKey(Key(clave))).painter!
        as PintorPrincesaSlime;

double altura(WidgetTester tester, String clave) => tester
    .widget<Positioned>(
      find
          .ancestor(
            of: find.byKey(Key(clave)),
            matching: find.byType(Positioned),
          )
          .first,
    )
    .bottom!;

Finder pintadoCon<T>() =>
    find.byWidgetPredicate((w) => w is CustomPaint && w.painter is T);

void main() {
  setUp(() => Decoraciones.animadas = true);
  tearDown(() => Decoraciones.animadas = false);

  group('Widgets: Reino de Slime, la tarjeta del ELO', () {
    testWidgets('Si gané, festeja con los bracitos arriba', (tester) async {
      await tarjeta(tester, gane);

      expect(find.byKey(const Key('npc-elo-slime-festeja')), findsOneWidget);
      expect(princesa(tester).feliz, isTrue);
      expect(find.byKey(const Key('monedas')), findsOneWidget);
      expect(pintadoCon<PintorMoneda>(), findsNothing);
      expect(find.byKey(const Key('monito-triste')), findsNothing);
      expect(find.text('¡Ganaste ELO!'), findsOneWidget);
    });

    testWidgets('Brinca y luego se calma', (tester) async {
      await tarjeta(tester, gane);
      final brincos = <double>{};
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        brincos.add(altura(tester, 'princesa-slime'));
      }
      expect(brincos.any((a) => a > 0), isTrue);

      await pasar(tester, 3000);
      expect(altura(tester, 'princesa-slime'), 0);
    });

    testWidgets('Si perdí, llora bajo la nubecita sin brincar', (tester) async {
      await tarjeta(tester, perdi);
      await pasar(tester, 300);
      final lagrima = princesa(tester).lagrima;
      await pasar(tester, 200);

      expect(find.byKey(const Key('npc-elo-slime-triste')), findsOneWidget);
      expect(princesa(tester).feliz, isFalse);
      expect(princesa(tester).encogido, isFalse);
      expect(princesa(tester).lagrima, isNot(lagrima));
      expect(pintadoCon<PintorNubeTriste>(), findsOneWidget);
      expect(find.byKey(const Key('monedas')), findsNothing);
      expect(altura(tester, 'princesa-slime'), 0);
    });

    testWidgets('Si no cambió, se encoge de hombros: «Ni fu ni fa»', (
      tester,
    ) async {
      await tarjeta(tester, igual);

      expect(
        find.descendant(
          of: find.byKey(const Key('elo-igual')),
          matching: find.byKey(const Key('npc-elo-slime-da-igual')),
        ),
        findsOneWidget,
      );
      expect(princesa(tester).encogido, isTrue);
      expect(find.text('Ni fu ni fa'), findsOneWidget);
      final globo = tester.getRect(find.byKey(const Key('globo-da-igual')));
      final texto = tester.getRect(find.text('Tu ELO no cambió'));
      expect(globo.overlaps(texto), isFalse);
    });

    testWidgets('Con «reducir movimiento» se ve quieta', (tester) async {
      await tarjeta(tester, gane, reducirMovimiento: true);

      expect(princesa(tester).feliz, isTrue);
      expect(altura(tester, 'princesa-slime'), 0);
      expect(tester.binding.transientCallbackCount, 0);
    });
  });

  group('Widgets: Reino de Slime, la copa del ganador', () {
    final victoria = find.byKey(const Key('victoria-slime'));

    testWidgets('No sale mientras se anima el ELO', (tester) async {
      await fin(tester);
      await pasar(tester, 2000);

      expect(victoria, findsNothing);
      expect(find.byKey(const Key('victoria-slime-esperando')), findsOneWidget);
    });

    testWidgets('Después, ella alza la copa con su bracito', (tester) async {
      await fin(tester);
      await pasar(tester, CelebracionElo.duracionTotal.inMilliseconds + 700);

      expect(victoria, findsOneWidget);
      for (final clave in ['princesa-slime-copa', 'copa-victoria']) {
        expect(
          find.descendant(of: victoria, matching: find.byKey(Key(clave))),
          findsOneWidget,
          reason: clave,
        );
      }
      expect(princesa(tester, 'princesa-slime-copa').copaEnAlto, isTrue);
      expect(find.text('¡Victoria!'), findsOneWidget);
      expect(find.text('La copa del Reino de Slime es tuya'), findsOneWidget);
    });

    testWidgets('La copa queda en la punta de su bracito', (tester) async {
      await fin(tester, reducirMovimiento: true);

      final copa = tester.getRect(find.byKey(const Key('copa-victoria')));
      final ella = tester.getRect(find.byKey(const Key('princesa-slime-copa')));
      final mano = Offset(
        ella.left + PintorPrincesaSlime.manoDeLaCopa.dx / 100 * ella.width,
        ella.top + PintorPrincesaSlime.manoDeLaCopa.dy / 125 * ella.height,
      );
      expect(copa.center.dx, closeTo(mano.dx, 1));
      expect(copa.bottom, closeTo(mano.dy + 4, 1));
    });

    testWidgets('Si empaté, se comparte la copa', (tester) async {
      await fin(tester, ganadores: const ['ana', 'luis']);
      await pasar(tester, 3500);

      expect(find.text('Compartes la copa del Reino de Slime'), findsOneWidget);
    });

    testWidgets('Si no gané, no hay copa', (tester) async {
      await fin(tester, ganadores: const ['luis']);
      await pasar(tester, 5000);

      expect(victoria, findsNothing);
    });
  });

  group('Unitarias: la princesa de slime', () {
    test('Solo el Reino de Slime la tiene, y tiene copa', () {
      expect(TemaMapa.reinoSlime.npcsElo, NpcsElo.princesaSlime);
      expect(VictoriaConCopa.tieneCopa(NpcsElo.princesaSlime), isTrue);
      // Ya todos los reinos tienen sus personajes.
      for (final n in [1, 2, 3, 4]) {
        expect(TemaMapa.de(n).npcsElo, isNot(NpcsElo.monito), reason: '$n');
      }
    });

    test('Se vuelve a pintar solo si cambia algo', () {
      const ella = PintorPrincesaSlime(feliz: true);
      expect(
        ella.shouldRepaint(const PintorPrincesaSlime(feliz: true)),
        isFalse,
      );
      for (final otra in const [
        PintorPrincesaSlime(feliz: false),
        PintorPrincesaSlime(feliz: true, meneo: 0.5),
        PintorPrincesaSlime(feliz: true, encogido: true),
        PintorPrincesaSlime(feliz: true, copaEnAlto: true),
        PintorPrincesaSlime(feliz: false, lagrima: 0.4),
      ]) {
        expect(ella.shouldRepaint(otra), isTrue);
      }
    });

    test('Se dibuja en todas sus poses, de cualquier tamaño', () {
      for (final escala in [0.5, 1.0, 2.0]) {
        final grabadora = ui.PictureRecorder();
        final lienzo = ui.Canvas(grabadora);
        for (final ella in const [
          PintorPrincesaSlime(feliz: true, meneo: -1),
          PintorPrincesaSlime(feliz: false, lagrima: 0.5),
          PintorPrincesaSlime(feliz: false, encogido: true, meneo: 0.5),
          PintorPrincesaSlime(feliz: true, copaEnAlto: true),
        ]) {
          ella.paint(lienzo, tamanoPrincesaSlime * escala);
        }
        expect(grabadora.endRecording(), isNotNull);
      }
    });
  });
}
