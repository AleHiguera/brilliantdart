// Prueba de widgets: el Mapa 4 convertido en el Reino de Slime (nombre,
// fondo, slime que gotea, colores verdes y el charco de los números
// iniciales), sin cambiar el juego.

import 'package:brilliant_mobile/chispas_subiendo.dart';
import 'package:brilliant_mobile/colores_zonas.dart';
import 'package:brilliant_mobile/copo_progreso.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/dulces_cayendo.dart';
import 'package:brilliant_mobile/gota_progreso.dart';
import 'package:brilliant_mobile/llama_progreso.dart';
import 'package:brilliant_mobile/main.dart';
import 'package:brilliant_mobile/menta_progreso.dart';
import 'package:brilliant_mobile/nieve_cayendo.dart';
import 'package:brilliant_mobile/paneles_juego.dart';
import 'package:brilliant_mobile/slime_goteando.dart';
import 'package:brilliant_mobile/tarjetas_sala.dart';
import 'package:brilliant_mobile/tema_mapa.dart';
import 'package:brilliantdart/mapa_cuatro.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// El menú, bajado hasta el Reino de Slime (la lista solo construye lo que
/// se ve).
Future<void> menu(WidgetTester tester) async {
  await tester.pumpWidget(const BrilliantApp());
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(const Key('map-option-4')),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Future<void> reinoSlime(WidgetTester tester) async {
  await menu(tester);
  await tester.tap(find.byKey(const Key('map-option-4')));
  await tester.pumpAndSettle();
}

Future<void> tablero(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: TableroPage(
        mapa: mapaCuatro,
        dados: DadosFijos([(1, 6)]),
        sonidoDados: SonidoFalso(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

BoxDecoration decoracion(WidgetTester tester, Finder finder) =>
    tester.widget<Container>(finder).decoration! as BoxDecoration;

void main() {
  group('Widgets: Reino de Slime en el menú', () {
    testWidgets('El Mapa 4 se llama Reino de Slime', (tester) async {
      await menu(tester);

      expect(
        tester.widget<Text>(find.byKey(const Key('map-name-4'))).data,
        'Reino de Slime',
      );
    });

    testWidgets('Abajo dice Mapa 4 con una gotita verde', (tester) async {
      await menu(tester);

      expect(
        tester.widget<Text>(find.byKey(const Key('map-number-4'))).data,
        'Mapa 4',
      );
      final icono = tester.widget<Icon>(find.byKey(const Key('map-icon-4')));
      expect(icono.icon, Icons.water_drop);
      expect(icono.color, ColoresSlime.verde);
    });

    testWidgets('Su tarjeta y su flecha son de slime', (tester) async {
      await menu(tester);

      expect(
        decoracion(tester, find.byKey(const Key('map-card-4'))).gradient,
        TemaMapa.reinoSlime.tarjetaDestacada,
      );
      expect(
        decoracion(tester, find.byKey(const Key('map-arrow-4'))).gradient,
        TemaMapa.reinoSlime.botonRedondo,
      );
    });
  });

  group('Widgets: el tablero del Reino de Slime', () {
    testWidgets('Arriba dice Reino de Slime', (tester) async {
      await reinoSlime(tester);

      expect(
        find.descendant(
          of: find.byType(AppBar).last,
          matching: find.text('Reino de Slime'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Tiene de fondo la cueva de slime', (tester) async {
      await reinoSlime(tester);

      final imagen = tester.widget<Image>(
        find.descendant(
          of: find.byKey(const Key('fondo-mapa')),
          matching: find.byKey(const Key('fondo-imagen')),
        ),
      );
      expect(
        (imagen.image as AssetImage).assetName,
        'assets/imagenes/fondo_reino_slime.jpg',
      );
    });

    testWidgets('Gotea slime detrás del tablero, nada de lo de otros reinos', (
      tester,
    ) async {
      await reinoSlime(tester);

      expect(find.byType(SlimeGoteando), findsOneWidget);
      expect(find.byType(NieveCayendo), findsNothing);
      expect(find.byType(ChispasSubiendo), findsNothing);
      expect(find.byType(DulcesCayendo), findsNothing);
      final capas = tester.widget<Stack>(
        find
            .descendant(
              of: find.byKey(const Key('fondo-mapa')),
              matching: find.byType(Stack),
            )
            .at(1),
      );
      expect(capas.children.last, isA<Scaffold>());
    });

    testWidgets('El slime cuelga desde debajo de la barra de arriba', (
      tester,
    ) async {
      await reinoSlime(tester);

      final barra = tester.getRect(find.byType(AppBar).last);
      final slime = tester.getRect(find.byKey(const Key('slime')));
      expect(slime.top, closeTo(barra.bottom, 1));
    });

    testWidgets('La barra de arriba es verde limón', (tester) async {
      await reinoSlime(tester);

      final barra = tester.widget<DecoratedBox>(
        find.byKey(const Key('fondo-barra')).last,
      );
      expect(
        (barra.decoration as BoxDecoration).gradient,
        TemaMapa.reinoSlime.barra,
      );
    });

    testWidgets('Los paneles son limón claro con borde verde', (tester) async {
      await tablero(tester);

      final panel = decoracion(tester, find.byKey(const Key('setup-panel')));
      expect(panel.color, ColoresSlime.tarjeta);
      expect((panel.border! as Border).top.color, ColoresSlime.borde);
    });

    testWidgets('El botón desactivado también va en verde', (tester) async {
      await tablero(tester);

      final boton = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(
        boton.style!.backgroundColor!.resolve({WidgetState.disabled}),
        ColoresSlime.borde,
      );
    });

    testWidgets('Los colores del tablero no cambian', (tester) async {
      await tablero(tester);

      for (final (fila, columna) in [(0, 0), (1, 1), (3, 3), (6, 6)]) {
        expect(
          TableroPage.colorEn(fila, columna, mapa: mapaCuatro),
          coloresZonas[mapaCuatro.tipoEn(fila, columna)],
        );
      }
      expect(find.byType(GridView), findsOneWidget);
    });
  });

  group('Widgets: el charco de slime de los números iniciales', () {
    testWidgets('En el Reino de Slime es un charco con gotas, no un círculo', (
      tester,
    ) async {
      await tablero(tester);

      expect(find.byType(GotaProgresoIniciales), findsOneWidget);
      for (final otro in [
        RuedaProgresoIniciales,
        CopoProgresoIniciales,
        LlamaProgresoIniciales,
        MentaProgresoIniciales,
      ]) {
        expect(find.byType(otro), findsNothing);
      }
      expect(find.text('0/6'), findsOneWidget);
    });

    testWidgets('Cuenta los números como antes', (tester) async {
      await tablero(tester);
      final celda = mapaCuatro.celdasIniciales.first;

      await tester.tap(find.byKey(Key('initial-cell-${celda.$1}-${celda.$2}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('initial-value-4')));
      await tester.pumpAndSettle();

      expect(find.text('1/6'), findsOneWidget);
      final pintor =
          tester
                  .widget<CustomPaint>(find.byKey(const Key('gota-progreso')))
                  .painter!
              as PintorGotaProgreso;
      expect(pintor.avance, 1);
    });

    testWidgets('Dice lo mismo a un lector de pantalla', (tester) async {
      await tablero(tester);

      expect(
        tester
            .widget<Semantics>(find.byKey(const Key('initial-progress')))
            .properties
            .label,
        '0 de 6 números iniciales colocados',
      );
    });

    testWidgets('Se dibuja sin errores vacío, a medias y lleno', (
      tester,
    ) async {
      for (final cantidad in [0, 3, 6]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: GotaProgresoIniciales(cantidad: cantidad)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('$cantidad/6'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Widgets: el nombre en las salas', () {
    testWidgets('La tarjeta del mapa en la sala dice Reino de Slime', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: TarjetaMapa(mapa: mapaCuatro)),
        ),
      );

      expect(
        tester.widget<Text>(find.byKey(const Key('sala-mapa'))).data,
        'Reino de Slime',
      );
    });
  });

  group('Widgets: slime goteando', () {
    setUp(() => Decoraciones.animadas = true);
    tearDown(() => Decoraciones.animadas = false);

    Future<void> slime(WidgetTester tester, {bool reducirMovimiento = false}) =>
        tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reducirMovimiento),
              child: const SizedBox(
                width: 300,
                height: 500,
                child: SlimeGoteando(),
              ),
            ),
          ),
        );

    PintorSlime pintor(WidgetTester tester) =>
        tester.widget<CustomPaint>(find.byKey(const Key('slime'))).painter!
            as PintorSlime;

    testWidgets('Se estira con el tiempo', (tester) async {
      await slime(tester);
      final hilo = pintor(tester).hilos.first..largo = 0;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(hilo.largo, greaterThan(0));
    });

    testWidgets('Cuando se estira del todo, la gota cae', (tester) async {
      await slime(tester);
      final hilo = pintor(tester).hilos.first;
      hilo.largo = hilo.largoMaximo - 0.0001;
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      final gota = hilo.gota!;
      final arriba = gota.y;
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(gota.y, greaterThan(arriba));
    });

    testWidgets('Con «reducir movimiento» se queda quieto', (tester) async {
      await slime(tester, reducirMovimiento: true);
      final antes = pintor(tester).hilos.first.largo;
      await tester.pump(const Duration(seconds: 1));

      expect(pintor(tester).hilos.first.largo, antes);
    });

    testWidgets('Los toques pasan a través del slime', (tester) async {
      var tocado = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            children: [
              Positioned.fill(child: GestureDetector(onTap: () => tocado++)),
              const Positioned.fill(child: SlimeGoteando()),
            ],
          ),
        ),
      );
      await tester.tapAt(const Offset(100, 150));

      expect(tocado, 1);
    });

    testWidgets('Se dibuja sin errores mientras gotea', (tester) async {
      await slime(tester);
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      expect(tester.binding.transientCallbackCount, 0);
    });
  });
}
