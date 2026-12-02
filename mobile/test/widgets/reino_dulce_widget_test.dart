// Prueba de widgets: el Mapa 3 convertido en el Reino Dulce (nombre, fondo,
// dulcecitos, colores pastel y el dulce de menta de los números iniciales),
// sin cambiar el juego.

import 'package:brilliant_mobile/chispas_subiendo.dart';
import 'package:brilliant_mobile/colores_zonas.dart';
import 'package:brilliant_mobile/copo_progreso.dart';
import 'package:brilliant_mobile/decoraciones.dart';
import 'package:brilliant_mobile/dulces.dart';
import 'package:brilliant_mobile/dulces_cayendo.dart';
import 'package:brilliant_mobile/llama_progreso.dart';
import 'package:brilliant_mobile/main.dart';
import 'package:brilliant_mobile/menta_progreso.dart';
import 'package:brilliant_mobile/nieve_cayendo.dart';
import 'package:brilliant_mobile/paneles_juego.dart';
import 'package:brilliant_mobile/tarjetas_sala.dart';
import 'package:brilliant_mobile/tema_mapa.dart';
import 'package:brilliantdart/mapa_tres.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// El menú, bajado hasta el Reino Dulce (la lista solo construye lo que se ve).
Future<void> menu(WidgetTester tester) async {
  await tester.pumpWidget(const BrilliantApp());
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(const Key('map-option-3')),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Future<void> reinoDulce(WidgetTester tester) async {
  await menu(tester);
  await tester.tap(find.byKey(const Key('map-option-3')));
  await tester.pumpAndSettle();
}

Future<void> tablero(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: TableroPage(
        mapa: mapaTres,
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
  group('Widgets: Reino Dulce en el menú', () {
    testWidgets('El Mapa 3 se llama Reino Dulce', (tester) async {
      await menu(tester);

      expect(
        tester.widget<Text>(find.byKey(const Key('map-name-3'))).data,
        'Reino Dulce',
      );
    });

    testWidgets('Abajo dice Mapa 3 con un heladito rosa', (tester) async {
      await menu(tester);

      expect(
        tester.widget<Text>(find.byKey(const Key('map-number-3'))).data,
        'Mapa 3',
      );
      final icono = tester.widget<Icon>(find.byKey(const Key('map-icon-3')));
      expect(icono.icon, Icons.icecream);
      expect(icono.color, ColoresDulce.rosa);
    });

    testWidgets('Su tarjeta y su flecha son de dulce', (tester) async {
      await menu(tester);

      expect(
        decoracion(tester, find.byKey(const Key('map-card-3'))).gradient,
        TemaMapa.reinoDulce.tarjetaDestacada,
      );
      expect(
        decoracion(tester, find.byKey(const Key('map-arrow-3'))).gradient,
        TemaMapa.reinoDulce.botonRedondo,
      );
    });
  });

  group('Widgets: el tablero del Reino Dulce', () {
    testWidgets('Arriba dice Reino Dulce', (tester) async {
      await reinoDulce(tester);

      expect(
        find.descendant(
          of: find.byType(AppBar).last,
          matching: find.text('Reino Dulce'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Tiene de fondo el castillo de dulce', (tester) async {
      await reinoDulce(tester);

      final imagen = tester.widget<Image>(
        find.descendant(
          of: find.byKey(const Key('fondo-mapa')),
          matching: find.byKey(const Key('fondo-imagen')),
        ),
      );
      expect(
        (imagen.image as AssetImage).assetName,
        'assets/imagenes/fondo_reino_dulce.jpg',
      );
    });

    testWidgets('Caen dulces detrás del tablero, no nieve ni brasas', (
      tester,
    ) async {
      await reinoDulce(tester);

      expect(find.byType(DulcesCayendo), findsOneWidget);
      expect(find.byType(NieveCayendo), findsNothing);
      expect(find.byType(ChispasSubiendo), findsNothing);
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

    testWidgets('La barra de arriba es rosa y lila', (tester) async {
      await reinoDulce(tester);

      final barra = tester.widget<DecoratedBox>(
        find.byKey(const Key('fondo-barra')).last,
      );
      expect(
        (barra.decoration as BoxDecoration).gradient,
        TemaMapa.reinoDulce.barra,
      );
    });

    testWidgets('Los paneles son blanco rosado con borde rosa', (tester) async {
      await tablero(tester);

      final panel = decoracion(tester, find.byKey(const Key('setup-panel')));
      expect(panel.color, ColoresDulce.tarjeta);
      expect((panel.border! as Border).top.color, ColoresDulce.borde);
    });

    testWidgets('El botón desactivado también va en rosa', (tester) async {
      await tablero(tester);

      final boton = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(
        boton.style!.backgroundColor!.resolve({WidgetState.disabled}),
        ColoresDulce.borde,
      );
    });

    testWidgets('Los colores del tablero no cambian', (tester) async {
      await tablero(tester);

      for (final (fila, columna) in [(0, 0), (2, 2), (4, 1), (6, 6)]) {
        expect(
          TableroPage.colorEn(fila, columna, mapa: mapaTres),
          coloresZonas[mapaTres.tipoEn(fila, columna)],
        );
      }
      expect(find.byType(GridView), findsOneWidget);
    });
  });

  group('Widgets: el dulce de menta de los números iniciales', () {
    testWidgets('En el Reino Dulce es un dulce de menta, no un círculo', (
      tester,
    ) async {
      await tablero(tester);

      expect(find.byType(MentaProgresoIniciales), findsOneWidget);
      expect(find.byType(RuedaProgresoIniciales), findsNothing);
      expect(find.byType(CopoProgresoIniciales), findsNothing);
      expect(find.byType(LlamaProgresoIniciales), findsNothing);
      expect(find.text('0/6'), findsOneWidget);
    });

    testWidgets('Cuenta los números como antes', (tester) async {
      await tablero(tester);
      final celda = mapaTres.celdasIniciales.first;

      await tester.tap(find.byKey(Key('initial-cell-${celda.$1}-${celda.$2}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('initial-value-4')));
      await tester.pumpAndSettle();

      expect(find.text('1/6'), findsOneWidget);
      final pintor =
          tester
                  .widget<CustomPaint>(find.byKey(const Key('menta-progreso')))
                  .painter!
              as PintorMentaProgreso;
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
            home: Scaffold(body: MentaProgresoIniciales(cantidad: cantidad)),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('$cantidad/6'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Widgets: el nombre en las salas', () {
    testWidgets('La tarjeta del mapa en la sala dice Reino Dulce', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: TarjetaMapa(mapa: mapaTres)),
        ),
      );

      expect(
        tester.widget<Text>(find.byKey(const Key('sala-mapa'))).data,
        'Reino Dulce',
      );
    });
  });

  group('Widgets: dulcecitos', () {
    setUp(() => Decoraciones.animadas = true);
    tearDown(() => Decoraciones.animadas = false);

    Future<void> dulces(
      WidgetTester tester, {
      bool reducirMovimiento = false,
    }) => tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reducirMovimiento),
          child: const SizedBox(
            width: 300,
            height: 400,
            child: DulcesCayendo(),
          ),
        ),
      ),
    );

    PintorDulces pintor(WidgetTester tester) =>
        tester.widget<CustomPaint>(find.byKey(const Key('dulces'))).painter!
            as PintorDulces;

    testWidgets('Caen y giran con el tiempo', (tester) async {
      await dulces(tester);
      final dulce = pintor(tester).dulces.first..y = 0.2;
      final giro = dulce.giro;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(dulce.y, greaterThan(0.2));
      expect(dulce.giro, isNot(giro));
    });

    testWidgets('Con «reducir movimiento» se quedan quietos', (tester) async {
      await dulces(tester, reducirMovimiento: true);
      final antes = pintor(tester).dulces.first.y;
      await tester.pump(const Duration(seconds: 1));

      expect(pintor(tester).dulces.first.y, antes);
    });

    testWidgets('Los toques pasan a través de los dulces', (tester) async {
      var tocado = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            children: [
              Positioned.fill(child: GestureDetector(onTap: () => tocado++)),
              const Positioned.fill(child: DulcesCayendo()),
            ],
          ),
        ),
      );
      await tester.tapAt(const Offset(100, 100));

      expect(tocado, 1);
    });

    testWidgets('Se dibujan sin errores mientras caen', (tester) async {
      await dulces(tester);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      expect(tester.binding.transientCallbackCount, 0);
    });

    test('La espiral de la paleta no cambia el brillo de los demás', () {
      Dulce dulce(TipoDulce tipo) => Dulce(
        x: 0.5,
        y: 0.5,
        tamano: 10,
        velocidad: 0,
        giro: 0,
        velocidadGiro: 0,
        tipo: tipo,
        color: 0,
      );
      final pintor = PintorDulces([
        dulce(TipoDulce.paleta),
        dulce(TipoDulce.gragea),
        dulce(TipoDulce.paleta),
      ]);
      void pintar(Canvas canvas) => pintor.paint(canvas, const Size(100, 100));

      // Dos veces: la segunda vuelta usa los mismos pinceles compartidos.
      for (var vuelta = 0; vuelta < 2; vuelta++) {
        expect(
          pintar,
          paints
            ..arc(style: PaintingStyle.stroke)
            // El brillo de la gragea sigue como relleno, no como trazo.
            ..line(color: const Color(0xCCFFFFFF), style: PaintingStyle.fill)
            ..arc(style: PaintingStyle.stroke),
        );
      }
    });
  });
}
