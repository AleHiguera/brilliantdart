// Prueba de widgets: la animación de mi ELO al terminar la partida (monedas
// si subió, personajito triste si bajó, nada si quedó igual).

import 'package:brilliant_mobile/celebracion_elo.dart';
import 'package:brilliant_mobile/datos_sala.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/npc_elo_fuego.dart';
import 'package:brilliant_mobile/npcs_elo_helado.dart';
import 'package:brilliant_mobile/panel_fin_compartido.dart';
import 'package:brilliant_mobile/pintores_npc.dart';
import 'package:brilliant_mobile/tema_mapa.dart';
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

Future<void> mostrar(
  WidgetTester tester,
  ResultadoEloJugador resultado, {
  bool reducirMovimiento = false,
  TemaMapa? tema,
}) => tester.pumpWidget(
  MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reducirMovimiento),
      child: Scaffold(
        body: Center(
          child: tema == null
              ? CelebracionElo(resultado: resultado)
              : AlcanceTemaMapa(
                  tema: tema,
                  child: CelebracionElo(resultado: resultado),
                ),
        ),
      ),
    ),
  ),
);

/// El número que se ve en el contador.
String contador(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const Key('elo-contador')))
    .textSpan!
    .toPlainText()
    .replaceAll('ELO ', '');

double saltoDelCambio(WidgetTester tester) => tester
    .widget<Transform>(
      find
          .ancestor(
            of: find.byKey(const Key('elo-cambio-animado')),
            matching: find.byType(Transform),
          )
          .first,
    )
    .transform
    .storage[0];

Future<void> pasar(WidgetTester tester, int milisegundos) async {
  for (var t = 0; t < milisegundos; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUp(() => Decoraciones.animadas = true);
  tearDown(() => Decoraciones.animadas = false);

  group('Widgets: gané ELO', () {
    testWidgets('Dice que gané ELO, en una tarjeta dorada', (tester) async {
      await mostrar(tester, gane);

      expect(find.byKey(const Key('elo-subio')), findsOneWidget);
      expect(find.text('¡Ganaste ELO!'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is PintorMoneda,
        ),
        findsOneWidget,
      );
    });

    testWidgets('El número empieza en el ELO de antes', (tester) async {
      await mostrar(tester, gane);

      expect(contador(tester), '1000');
    });

    testWidgets('Va subiendo de a poco', (tester) async {
      await mostrar(tester, gane);
      await pasar(tester, 500);

      final valor = int.parse(contador(tester));
      expect(valor, greaterThan(1000));
      expect(valor, lessThan(1016));
    });

    testWidgets('Termina en el ELO nuevo', (tester) async {
      await mostrar(tester, gane);
      await pasar(tester, 2000);

      expect(contador(tester), '1016');
    });

    testWidgets('Brotan monedas que se mueven', (tester) async {
      await mostrar(tester, gane);
      await pasar(tester, 100);
      final pintor =
          tester.widget<CustomPaint>(find.byKey(const Key('monedas'))).painter!
              as PintorLluviaMonedas;
      final antes = pintor.monedas.first.y;
      await pasar(tester, 200);

      expect(pintor.monedas.length, 12);
      expect(pintor.monedas.first.y, isNot(antes));
    });

    testWidgets('El +16 salta al terminar de contar', (tester) async {
      await mostrar(tester, gane);
      expect(saltoDelCambio(tester), 0);

      await pasar(tester, 2200);
      expect(saltoDelCambio(tester), closeTo(1, 0.01));
      expect(
        find.descendant(
          of: find.byKey(const Key('elo-cambio-animado')),
          matching: find.text('+16'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('La animación termina sola', (tester) async {
      await mostrar(tester, gane);
      await pasar(tester, 4000);

      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Las monedas no estorban los toques', (tester) async {
      await mostrar(tester, gane);
      await pasar(tester, 100);

      expect(
        find.ancestor(
          of: find.byKey(const Key('monedas')),
          matching: find.byType(IgnorePointer),
        ),
        findsWidgets,
      );
    });
  });

  group('Widgets: perdí ELO', () {
    testWidgets('Sale el personajito triste bajo su nubecita', (tester) async {
      await mostrar(tester, perdi);

      expect(find.byKey(const Key('elo-bajo')), findsOneWidget);
      expect(find.text('Perdiste ELO'), findsOneWidget);
      expect(find.byKey(const Key('monito-triste')), findsOneWidget);
      final nino =
          tester
                  .widget<CustomPaint>(
                    find.byWidgetPredicate(
                      (w) => w is CustomPaint && w.painter is PintorNino,
                    ),
                  )
                  .painter!
              as PintorNino;
      expect(nino.triste, isTrue);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is PintorNubeTriste,
        ),
        findsOneWidget,
      );
    });

    testWidgets('No salen monedas', (tester) async {
      await mostrar(tester, perdi);
      await pasar(tester, 300);

      expect(find.byKey(const Key('monedas')), findsNothing);
      expect(find.text('¡Ganaste ELO!'), findsNothing);
    });

    testWidgets('El número baja contando', (tester) async {
      await mostrar(tester, perdi);
      expect(contador(tester), '40');

      await pasar(tester, 500);
      final valor = int.parse(contador(tester));
      expect(valor, lessThan(40));
      expect(valor, greaterThan(32));

      await pasar(tester, 2000);
      expect(contador(tester), '32');
    });

    testWidgets('Al final dice −8 en rojo', (tester) async {
      await mostrar(tester, perdi);
      await pasar(tester, 2500);

      final texto = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('elo-cambio-animado')),
          matching: find.text('−8'),
        ),
      );
      expect(texto.style!.color, const Color(0xFFB3261E));
    });
  });

  group('Widgets: quedé igual', () {
    testWidgets('No pasa nada: no se muestra', (tester) async {
      await mostrar(tester, igual);
      await pasar(tester, 500);

      expect(find.byKey(const Key('elo-subio')), findsNothing);
      expect(find.byKey(const Key('elo-bajo')), findsNothing);
      expect(find.byKey(const Key('elo-contador')), findsNothing);
    });
  });

  group('Widgets: sin animación', () {
    testWidgets('Con «reducir movimiento» se ve directo cómo quedó', (
      tester,
    ) async {
      await mostrar(tester, gane, reducirMovimiento: true);

      expect(contador(tester), '1016');
      expect(saltoDelCambio(tester), closeTo(1, 0.01));
      expect(find.byKey(const Key('monedas')), findsNothing);
      await pasar(tester, 1000);
      expect(contador(tester), '1016');
    });

    testWidgets('Con los adornos apagados también', (tester) async {
      Decoraciones.animadas = false;
      await mostrar(tester, perdi);

      expect(contador(tester), '32');
      expect(find.byKey(const Key('monito-triste')), findsOneWidget);
    });
  });

  group('Widgets: en la pantalla final', () {
    Future<void> fin(
      WidgetTester tester,
      Map<String, ResultadoEloJugador> resultados,
    ) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PanelFinCompartido(
              ganadores: const ['ana'],
              usuario: 'ana',
              puntos: const {'ana': 8, 'luis': 3},
              jugadores: const ['ana', 'luis'],
              meta: 26,
              onVolver: () {},
              resultadosElo: resultados,
            ),
          ),
        ),
      ),
    );

    testWidgets('Sale mi animación arriba de la tabla', (tester) async {
      await fin(tester, {
        'ana': gane,
        'luis': (lugar: 2, antes: 1000, cambio: -16, despues: 984),
      });

      expect(find.byKey(const Key('celebracion-elo')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('celebracion-elo'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('clasificacion'))).dy),
      );
    });

    testWidgets('Es la mía, no la de otro jugador', (tester) async {
      await fin(tester, {'ana': perdi, 'luis': gane});

      expect(find.byKey(const Key('elo-bajo')), findsOneWidget);
      expect(find.byKey(const Key('elo-subio')), findsNothing);
    });

    testWidgets('Sin mi resultado de ELO no sale', (tester) async {
      await fin(tester, {'luis': gane});

      expect(find.byKey(const Key('celebracion-elo')), findsNothing);
    });

    testWidgets('La tabla con el ELO de todos sigue igual', (tester) async {
      await fin(tester, {
        'ana': gane,
        'luis': (lugar: 2, antes: 1000, cambio: -16, despues: 984),
      });

      expect(find.byKey(const Key('elo-ana')), findsOneWidget);
      expect(find.byKey(const Key('elo-luis')), findsOneWidget);
    });
  });

  group('Widgets: el rey de hielo y su pingüino en el Reino Helado', () {
    setUp(() => Decoraciones.animadas = true);
    tearDown(() => Decoraciones.animadas = false);

    PintorReyHielo rey(WidgetTester tester) =>
        tester.widget<CustomPaint>(find.byKey(const Key('rey-hielo'))).painter!
            as PintorReyHielo;

    PintorPinguino pinguino(WidgetTester tester) =>
        tester.widget<CustomPaint>(find.byKey(const Key('pinguino'))).painter!
            as PintorPinguino;

    /// Qué tan arriba va cada uno (lo que brinca).
    List<double> alturas(WidgetTester tester) => [
      for (final clave in ['rey-hielo', 'pinguino'])
        tester
            .widget<Positioned>(
              find
                  .ancestor(
                    of: find.byKey(Key(clave)),
                    matching: find.byType(Positioned),
                  )
                  .first,
            )
            .bottom!,
    ];

    Finder pintadoCon<T>() =>
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is T);

    testWidgets('Si gané, salen los dos festejando', (tester) async {
      await mostrar(tester, gane, tema: TemaMapa.reinoHelado);

      expect(find.byKey(const Key('npcs-elo-helado-festejan')), findsOneWidget);
      expect(rey(tester).feliz, isTrue);
      expect(pinguino(tester).feliz, isTrue);
      expect(find.text('¡Ganaste ELO!'), findsOneWidget);
    });

    testWidgets('En vez de la moneda grande; las monedas siguen saltando', (
      tester,
    ) async {
      await mostrar(tester, gane, tema: TemaMapa.reinoHelado);

      expect(pintadoCon<PintorMoneda>(), findsNothing);
      expect(find.byKey(const Key('monedas')), findsOneWidget);
    });

    testWidgets('Brincan y menean los brazos, y al final se calman', (
      tester,
    ) async {
      await mostrar(tester, gane, tema: TemaMapa.reinoHelado);
      await pasar(tester, 300);
      final brinco = alturas(tester);
      final manos = rey(tester).meneo;
      await pasar(tester, 100);

      expect(brinco.any((a) => a > 0), isTrue);
      expect(rey(tester).meneo, isNot(manos));

      await pasar(tester, 3000);
      expect(alturas(tester), [0, 0]);
    });

    testWidgets('Si perdí, salen los dos tristes bajo la nubecita', (
      tester,
    ) async {
      await mostrar(tester, perdi, tema: TemaMapa.reinoHelado);

      expect(find.byKey(const Key('npcs-elo-helado-tristes')), findsOneWidget);
      expect(rey(tester).feliz, isFalse);
      expect(pinguino(tester).feliz, isFalse);
      expect(pintadoCon<PintorNubeTriste>(), findsOneWidget);
      // Ni el personajito del menú ni monedas.
      expect(find.byKey(const Key('monito-triste')), findsNothing);
      expect(find.byKey(const Key('monedas')), findsNothing);
      expect(find.text('Perdiste ELO'), findsOneWidget);
    });

    testWidgets('Tristes no brincan, y les van cayendo las lágrimas', (
      tester,
    ) async {
      await mostrar(tester, perdi, tema: TemaMapa.reinoHelado);
      await pasar(tester, 300);
      final lagrima = rey(tester).lagrima;
      await pasar(tester, 200);

      expect(alturas(tester), [0, 0]);
      expect(rey(tester).lagrima, isNot(lagrima));
    });

    testWidgets('El ELO cuenta igual que en los otros mapas', (tester) async {
      await mostrar(tester, perdi, tema: TemaMapa.reinoHelado);
      expect(contador(tester), '40');
      await pasar(tester, 3000);
      expect(contador(tester), '32');
    });

    testWidgets('Si quedé igual, se encogen de hombros', (tester) async {
      await mostrar(tester, igual, tema: TemaMapa.reinoHelado);

      expect(find.byKey(const Key('npcs-elo-helado-da-igual')), findsOneWidget);
      expect(rey(tester).encogido, isTrue);
      expect(pinguino(tester).encogido, isTrue);
    });

    testWidgets('Con «reducir movimiento» se ven quietos', (tester) async {
      await mostrar(
        tester,
        gane,
        tema: TemaMapa.reinoHelado,
        reducirMovimiento: true,
      );

      expect(rey(tester).feliz, isTrue);
      expect(alturas(tester), [0, 0]);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('En los otros mapas sigue la moneda y el personajito', (
      tester,
    ) async {
      for (final tema in <TemaMapa?>[
        null,
        TemaMapa.reinoDulce,
        TemaMapa.reinoSlime,
      ]) {
        await mostrar(tester, gane, tema: tema);
        expect(
          pintadoCon<PintorMoneda>(),
          findsOneWidget,
          reason: tema?.nombre ?? 'sin tema',
        );
        expect(find.byKey(const Key('rey-hielo')), findsNothing);
        await tester.pumpWidget(const SizedBox());

        await mostrar(tester, perdi, tema: tema);
        expect(find.byKey(const Key('monito-triste')), findsOneWidget);
        expect(find.byKey(const Key('pinguino')), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('En la pantalla final del Reino Helado también salen', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AlcanceTemaMapa(
                tema: TemaMapa.reinoHelado,
                child: PanelFinCompartido(
                  ganadores: const ['ana'],
                  usuario: 'ana',
                  puntos: const {'ana': 8, 'luis': 3},
                  jugadores: const ['ana', 'luis'],
                  meta: 26,
                  onVolver: () {},
                  resultadosElo: const {'ana': gane},
                ),
              ),
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byKey(const Key('celebracion-elo')),
          matching: find.byKey(const Key('npcs-elo-helado-festejan')),
        ),
        findsOneWidget,
      );
    });
  });

  group('Widgets: la princesa de fuego en el Reino del Fuego', () {
    setUp(() => Decoraciones.animadas = true);
    tearDown(() => Decoraciones.animadas = false);

    PintorPrincesaFuego princesa(WidgetTester tester) =>
        tester
                .widget<CustomPaint>(find.byKey(const Key('princesa-fuego')))
                .painter!
            as PintorPrincesaFuego;

    double altura(WidgetTester tester) => tester
        .widget<Positioned>(
          find
              .ancestor(
                of: find.byKey(const Key('princesa-fuego')),
                matching: find.byType(Positioned),
              )
              .first,
        )
        .bottom!;

    Finder pintadoCon<T>() =>
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is T);

    testWidgets('Si gané, festeja entre brasas', (tester) async {
      await mostrar(tester, gane, tema: TemaMapa.reinoDelFuego);

      expect(find.byKey(const Key('npc-elo-fuego-festeja')), findsOneWidget);
      expect(princesa(tester).feliz, isTrue);
      expect(find.byKey(const Key('brasas-festejo')), findsOneWidget);
      expect(find.text('¡Ganaste ELO!'), findsOneWidget);
    });

    testWidgets('Sale ella sola: ni la moneda, ni el rey, ni el monito', (
      tester,
    ) async {
      await mostrar(tester, gane, tema: TemaMapa.reinoDelFuego);

      expect(pintadoCon<PintorMoneda>(), findsNothing);
      expect(find.byKey(const Key('rey-hielo')), findsNothing);
      expect(find.byKey(const Key('pinguino')), findsNothing);
      // Las monedas siguen saltando.
      expect(find.byKey(const Key('monedas')), findsOneWidget);

      await mostrar(tester, perdi, tema: TemaMapa.reinoDelFuego);
      expect(find.byKey(const Key('monito-triste')), findsNothing);
      expect(find.byKey(const Key('rey-hielo')), findsNothing);
    });

    testWidgets('Brinca, titila su llama y al final se calma', (tester) async {
      await mostrar(tester, gane, tema: TemaMapa.reinoDelFuego);
      final alturas = <double>{};
      final llamas = <double>{};
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        alturas.add(altura(tester));
        llamas.add(princesa(tester).meneo);
      }
      expect(alturas.any((a) => a > 0), isTrue);
      expect(llamas.length, greaterThan(1));

      await pasar(tester, 3000);
      expect(altura(tester), 0);
    });

    testWidgets('Si perdí, llora bajo la nubecita y no brinca', (tester) async {
      await mostrar(tester, perdi, tema: TemaMapa.reinoDelFuego);
      await pasar(tester, 300);
      final lagrima = princesa(tester).lagrima;
      await pasar(tester, 200);

      expect(find.byKey(const Key('npc-elo-fuego-triste')), findsOneWidget);
      expect(princesa(tester).feliz, isFalse);
      expect(princesa(tester).lagrima, isNot(lagrima));
      expect(pintadoCon<PintorNubeTriste>(), findsOneWidget);
      expect(find.byKey(const Key('brasas-festejo')), findsNothing);
      expect(find.byKey(const Key('monedas')), findsNothing);
      expect(altura(tester), 0);
      expect(find.text('Perdiste ELO'), findsOneWidget);
    });

    testWidgets('Con «reducir movimiento» se ve quieta', (tester) async {
      await mostrar(
        tester,
        gane,
        tema: TemaMapa.reinoDelFuego,
        reducirMovimiento: true,
      );

      expect(princesa(tester).feliz, isTrue);
      expect(altura(tester), 0);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('En el Reino Helado no sale ella', (tester) async {
      await mostrar(tester, gane, tema: TemaMapa.reinoHelado);

      expect(find.byKey(const Key('princesa-fuego')), findsNothing);
      expect(find.byKey(const Key('rey-hielo')), findsOneWidget);
    });
  });

  group('Widgets: si el ELO no cambió', () {
    setUp(() => Decoraciones.animadas = true);
    tearDown(() => Decoraciones.animadas = false);

    Finder tarjeta() => find.byKey(const Key('elo-igual'));

    Finder enTarjeta(Finder buscado) =>
        find.descendant(of: tarjeta(), matching: buscado);

    testWidgets('En el Reino Helado: el rey y el pingüino, «Ni fu ni fa»', (
      tester,
    ) async {
      await mostrar(tester, igual, tema: TemaMapa.reinoHelado);

      expect(tarjeta(), findsOneWidget);
      expect(enTarjeta(find.byKey(const Key('rey-hielo'))), findsOneWidget);
      expect(enTarjeta(find.byKey(const Key('pinguino'))), findsOneWidget);
      expect(enTarjeta(find.text('Ni fu ni fa')), findsOneWidget);
      expect(enTarjeta(find.text('Tu ELO no cambió')), findsOneWidget);
      expect(enTarjeta(find.text('±0')), findsOneWidget);
      expect(contador(tester), '500');
    });

    testWidgets('En el Reino del Fuego: la princesa, «Ni fu ni fa»', (
      tester,
    ) async {
      await mostrar(tester, igual, tema: TemaMapa.reinoDelFuego);

      expect(tarjeta(), findsOneWidget);
      expect(
        enTarjeta(find.byKey(const Key('npc-elo-fuego-da-igual'))),
        findsOneWidget,
      );
      final princesa =
          tester
                  .widget<CustomPaint>(find.byKey(const Key('princesa-fuego')))
                  .painter!
              as PintorPrincesaFuego;
      expect(princesa.encogido, isTrue);
      expect(princesa.feliz, isFalse);
      expect(enTarjeta(find.text('Ni fu ni fa')), findsOneWidget);
      expect(enTarjeta(find.text('±0')), findsOneWidget);
      // Ni festeja ni llora: sin brasas, sin nube, sin monedas.
      expect(find.byKey(const Key('brasas-festejo')), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is PintorNubeTriste,
        ),
        findsNothing,
      );
      expect(find.byKey(const Key('monedas')), findsNothing);
    });

    testWidgets('Se encogen de hombros: suben y bajan, sin brincar', (
      tester,
    ) async {
      await mostrar(tester, igual, tema: TemaMapa.reinoHelado);
      final hombros = <double>{};
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 80));
        final rey =
            tester
                    .widget<CustomPaint>(find.byKey(const Key('rey-hielo')))
                    .painter!
                as PintorReyHielo;
        hombros.add(rey.meneo);
      }
      expect(hombros.length, greaterThan(1));
      final alturaRey = tester
          .widget<Positioned>(
            find
                .ancestor(
                  of: find.byKey(const Key('rey-hielo')),
                  matching: find.byType(Positioned),
                )
                .first,
          )
          .bottom;
      expect(alturaRey, 0);
    });

    testWidgets('El globito no tapa el texto', (tester) async {
      for (final tema in [TemaMapa.reinoHelado, TemaMapa.reinoDelFuego]) {
        await mostrar(tester, igual, tema: tema);
        final globo = tester.getRect(find.byKey(const Key('globo-da-igual')));
        final texto = tester.getRect(find.text('Tu ELO no cambió'));
        expect(globo.overlaps(texto), isFalse, reason: tema.nombre);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('En los mapas sin personajes sigue sin salir nada', (
      tester,
    ) async {
      for (final tema in <TemaMapa?>[
        null,
        TemaMapa.reinoDulce,
        TemaMapa.reinoSlime,
      ]) {
        await mostrar(tester, igual, tema: tema);
        expect(tarjeta(), findsNothing, reason: tema?.nombre ?? 'sin tema');
        expect(find.byKey(const Key('elo-contador')), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('Con «reducir movimiento» se ven quietos', (tester) async {
      await mostrar(
        tester,
        igual,
        tema: TemaMapa.reinoDelFuego,
        reducirMovimiento: true,
      );

      expect(tarjeta(), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    });
  });

  group('Unitarias: la pose «da igual»', () {
    test('Los hombros suben y bajan entre 0 y 1', () {
      for (var t = 0.0; t < 4; t += 0.05) {
        expect(NpcsEloHelado.encogimiento(t, 0), inInclusiveRange(0, 1));
      }
    });

    test('Encogido o no, se vuelve a pintar', () {
      expect(
        const PintorReyHielo(
          feliz: false,
        ).shouldRepaint(const PintorReyHielo(feliz: false, encogido: true)),
        isTrue,
      );
      expect(
        const PintorPinguino(
          feliz: false,
        ).shouldRepaint(const PintorPinguino(feliz: false, encogido: true)),
        isTrue,
      );
      expect(
        const PintorPrincesaFuego(feliz: false).shouldRepaint(
          const PintorPrincesaFuego(feliz: false, encogido: true),
        ),
        isTrue,
      );
    });
  });
}
