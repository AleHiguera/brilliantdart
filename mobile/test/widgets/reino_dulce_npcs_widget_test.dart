// Prueba de widgets: en el Reino Dulce, la princesa de chicle y el mayordomo
// de menta festejan al ganar ELO, se ponen tristes al perder, se encogen de
// hombros si no cambia y, al ganar la partida, levantan juntos la copa.

import 'dart:ui' as ui;

import 'package:brilliant_mobile/celebracion_elo.dart';
import 'package:brilliant_mobile/datos_sala.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/npcs_elo_dulce.dart';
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
  TemaMapa tema = TemaMapa.reinoDulce,
  bool reducirMovimiento = false,
}) => tester.pumpWidget(
  MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reducirMovimiento),
      child: Scaffold(
        body: Center(
          child: AlcanceTemaMapa(
            tema: tema,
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
            tema: TemaMapa.reinoDulce,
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

PintorPrincesaDulce princesa(
  WidgetTester tester, [
  String clave = 'princesa-dulce',
]) =>
    tester.widget<CustomPaint>(find.byKey(Key(clave))).painter!
        as PintorPrincesaDulce;

PintorMentita mentita(WidgetTester tester, [String clave = 'mentita']) =>
    tester.widget<CustomPaint>(find.byKey(Key(clave))).painter!
        as PintorMentita;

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

  group('Widgets: Reino Dulce, si gané ELO', () {
    testWidgets('Festejan los dos con los brazos arriba', (tester) async {
      await tarjeta(tester, gane);

      expect(find.byKey(const Key('npcs-elo-dulce-festejan')), findsOneWidget);
      expect(princesa(tester).feliz, isTrue);
      expect(mentita(tester).feliz, isTrue);
      expect(find.text('¡Ganaste ELO!'), findsOneWidget);
      // Las monedas siguen; ni la moneda grande ni otros personajes.
      expect(find.byKey(const Key('monedas')), findsOneWidget);
      expect(pintadoCon<PintorMoneda>(), findsNothing);
      expect(find.byKey(const Key('rey-hielo')), findsNothing);
      expect(find.byKey(const Key('princesa-fuego')), findsNothing);
    });

    testWidgets('Brincan y luego se calman', (tester) async {
      await tarjeta(tester, gane);
      final brincos = <double>{};
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        brincos
          ..add(altura(tester, 'princesa-dulce'))
          ..add(altura(tester, 'mentita'));
      }
      expect(brincos.any((a) => a > 0), isTrue);

      await pasar(tester, 3000);
      expect(altura(tester, 'princesa-dulce'), 0);
      expect(altura(tester, 'mentita'), 0);
    });
  });

  group('Widgets: Reino Dulce, si perdí ELO', () {
    testWidgets('Están tristes bajo la nubecita, sin brincar', (tester) async {
      await tarjeta(tester, perdi);
      await pasar(tester, 300);
      final lagrima = mentita(tester).lagrima;
      await pasar(tester, 200);

      expect(find.byKey(const Key('npcs-elo-dulce-tristes')), findsOneWidget);
      expect(princesa(tester).feliz, isFalse);
      expect(princesa(tester).encogido, isFalse);
      expect(mentita(tester).feliz, isFalse);
      expect(mentita(tester).lagrima, isNot(lagrima));
      expect(pintadoCon<PintorNubeTriste>(), findsOneWidget);
      expect(find.byKey(const Key('monito-triste')), findsNothing);
      expect(altura(tester, 'princesa-dulce'), 0);
      expect(find.text('Perdiste ELO'), findsOneWidget);
    });
  });

  group('Widgets: Reino Dulce, si el ELO no cambió', () {
    testWidgets('Se encogen de hombros: «Ni fu ni fa»', (tester) async {
      await tarjeta(tester, igual);

      final tarjetaIgual = find.byKey(const Key('elo-igual'));
      expect(tarjetaIgual, findsOneWidget);
      expect(
        find.descendant(
          of: tarjetaIgual,
          matching: find.byKey(const Key('npcs-elo-dulce-da-igual')),
        ),
        findsOneWidget,
      );
      expect(princesa(tester).encogido, isTrue);
      expect(mentita(tester).encogido, isTrue);
      expect(find.text('Ni fu ni fa'), findsOneWidget);
      expect(find.text('Tu ELO no cambió'), findsOneWidget);
      expect(pintadoCon<PintorNubeTriste>(), findsNothing);
    });

    testWidgets('El globito no tapa el texto', (tester) async {
      await tarjeta(tester, igual);

      final globo = tester.getRect(find.byKey(const Key('globo-da-igual')));
      final texto = tester.getRect(find.text('Tu ELO no cambió'));
      expect(globo.overlaps(texto), isFalse);
    });
  });

  group('Widgets: Reino Dulce, la copa del ganador', () {
    final victoria = find.byKey(const Key('victoria-dulce'));

    testWidgets('No sale mientras se anima el ELO', (tester) async {
      await fin(tester);
      await pasar(tester, 2000);

      expect(victoria, findsNothing);
      expect(find.byKey(const Key('victoria-dulce-esperando')), findsOneWidget);
    });

    testWidgets('Después, los dos levantan la copa juntos', (tester) async {
      await fin(tester);
      await pasar(tester, CelebracionElo.duracionTotal.inMilliseconds + 700);

      expect(victoria, findsOneWidget);
      for (final clave in [
        'princesa-dulce-copa',
        'mentita-copa',
        'copa-victoria',
      ]) {
        expect(
          find.descendant(of: victoria, matching: find.byKey(Key(clave))),
          findsOneWidget,
          reason: clave,
        );
      }
      expect(princesa(tester, 'princesa-dulce-copa').copaEnAlto, isTrue);
      expect(mentita(tester, 'mentita-copa').copaEnAlto, isTrue);
      expect(find.text('¡Victoria!'), findsOneWidget);
      expect(find.text('La copa del Reino Dulce es tuya'), findsOneWidget);
    });

    testWidgets('La copa queda entre las manos de los dos', (tester) async {
      await fin(tester, reducirMovimiento: true);

      final copa = tester.getRect(find.byKey(const Key('copa-victoria')));
      final ella = tester.getRect(find.byKey(const Key('princesa-dulce-copa')));
      final el = tester.getRect(find.byKey(const Key('mentita-copa')));
      final manoElla = Offset(
        ella.left + PintorPrincesaDulce.manoDeLaCopa.dx / 100 * ella.width,
        ella.top + PintorPrincesaDulce.manoDeLaCopa.dy / 200 * ella.height,
      );
      final manoEl = Offset(
        el.left + PintorMentita.manoDeLaCopa.dx / 100 * el.width,
        el.top + PintorMentita.manoDeLaCopa.dy / 140 * el.height,
      );
      // La base de la copa está entre las dos manos y a su altura.
      expect(copa.center.dx, closeTo((manoElla.dx + manoEl.dx) / 2, 1));
      expect(manoElla.dx, lessThan(copa.center.dx));
      expect(manoEl.dx, greaterThan(copa.center.dx));
      expect((copa.bottom - manoElla.dy).abs(), lessThan(6));
      expect((copa.bottom - manoEl.dy).abs(), lessThan(8));
    });

    testWidgets('Si empaté, se comparte la copa', (tester) async {
      await fin(tester, ganadores: const ['ana', 'luis']);
      await pasar(tester, 3500);

      expect(find.text('Compartes la copa del Reino Dulce'), findsOneWidget);
    });

    testWidgets('Si no gané, no hay copa', (tester) async {
      await fin(tester, ganadores: const ['luis']);
      await pasar(tester, 5000);

      expect(victoria, findsNothing);
    });
  });

  group('Unitarias: los personajes del Reino Dulce', () {
    test('Solo el Reino Dulce los tiene, y tiene copa', () {
      expect(TemaMapa.reinoDulce.npcsElo, NpcsElo.princesaYMentita);
      expect(TemaMapa.reinoHelado.npcsElo, NpcsElo.reyYPinguino);
      expect(TemaMapa.reinoDelFuego.npcsElo, NpcsElo.princesaFuego);
      expect(TemaMapa.reinoSlime.npcsElo, NpcsElo.princesaSlime);
      expect(VictoriaConCopa.tieneCopa(NpcsElo.princesaYMentita), isTrue);
    });

    test('El mayordomo tiene sus picos rojos alrededor, no abajo', () {
      for (final grados in PintorMentita.picos) {
        // Ninguno apunta hacia abajo, donde va el traje.
        expect(grados, isNot(inInclusiveRange(30, 150)));
      }
      expect(PintorMentita.picos.length, greaterThanOrEqualTo(6));
    });

    test('Se vuelven a pintar solo si cambia algo', () {
      const ella = PintorPrincesaDulce(feliz: true);
      expect(
        ella.shouldRepaint(const PintorPrincesaDulce(feliz: true)),
        isFalse,
      );
      for (final otra in const [
        PintorPrincesaDulce(feliz: false),
        PintorPrincesaDulce(feliz: true, meneo: 0.5),
        PintorPrincesaDulce(feliz: true, encogido: true),
        PintorPrincesaDulce(feliz: true, copaEnAlto: true),
      ]) {
        expect(ella.shouldRepaint(otra), isTrue);
      }
      const el = PintorMentita(feliz: true);
      expect(el.shouldRepaint(const PintorMentita(feliz: true)), isFalse);
      expect(el.shouldRepaint(const PintorMentita(feliz: false)), isTrue);
      expect(
        el.shouldRepaint(const PintorMentita(feliz: true, copaEnAlto: true)),
        isTrue,
      );
    });

    test('Se dibujan en todas sus poses, de cualquier tamaño', () {
      for (final escala in [0.5, 1.0, 2.0]) {
        final grabadora = ui.PictureRecorder();
        final lienzo = ui.Canvas(grabadora);
        for (final ella in const [
          PintorPrincesaDulce(feliz: true, meneo: 1),
          PintorPrincesaDulce(feliz: false, lagrima: 0.5),
          PintorPrincesaDulce(feliz: false, encogido: true, meneo: 0.5),
          PintorPrincesaDulce(feliz: true, copaEnAlto: true),
        ]) {
          ella.paint(lienzo, tamanoPrincesaDulce * escala);
        }
        for (final el in const [
          PintorMentita(feliz: true, meneo: -1),
          PintorMentita(feliz: false, lagrima: 0.5),
          PintorMentita(feliz: false, encogido: true, meneo: 0.5),
          PintorMentita(feliz: true, copaEnAlto: true),
        ]) {
          el.paint(lienzo, tamanoMentita * escala);
        }
        expect(grabadora.endRecording(), isNotNull);
      }
    });
  });
}
