// Capturas de la animación del ELO al terminar (no es parte de las pruebas).
// Uso: CAPTURAS=<carpeta> flutter test test_captura/captura_celebracion_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:brilliant_mobile/celebracion_elo.dart';
import 'package:brilliant_mobile/panel_fin_compartido.dart';
import 'package:brilliant_mobile/tema_mapa.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _flutter = File(Platform.resolvedExecutable).parent.parent.parent.parent;
final _fuentes = '${_flutter.path}/artifacts/material_fonts';

Future<void> _cargarFuente(String familia, List<String> archivos) async {
  final cargador = FontLoader(familia);
  for (final archivo in archivos) {
    final bytes = File('$_fuentes/$archivo').readAsBytesSync();
    cargador.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await cargador.load();
}

Future<void> guardar(WidgetTester tester, GlobalKey clave, String nombre) =>
    tester.runAsync(() async {
      final limite =
          clave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final imagen = await limite.toImage(pixelRatio: 3);
      final png = await imagen.toByteData(format: ui.ImageByteFormat.png);
      File(
        '${Platform.environment['CAPTURAS']}/$nombre.png',
      ).writeAsBytesSync(png!.buffer.asUint8List());
    });

Future<GlobalKey> mostrar(
  WidgetTester tester,
  ({int lugar, int antes, int cambio, int despues}) resultado, {
  TemaMapa? tema,
}) async {
  final clave = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: 'Roboto'),
      home: Material(
        child: Center(
          child: RepaintBoundary(
            key: clave,
            child: Container(
              width: 340,
              color: const Color(0xFFFFF8E8),
              padding: const EdgeInsets.fromLTRB(12, 70, 12, 12),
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
    ),
  );
  return clave;
}

Future<void> pasar(WidgetTester tester, int milisegundos) async {
  for (var t = 0; t < milisegundos; t += 50) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(() async {
    await _cargarFuente('Roboto', [
      'Roboto-Regular.ttf',
      'Roboto-Bold.ttf',
      'Roboto-Black.ttf',
    ]);
  });

  testWidgets('gana', (tester) async {
    final clave = await mostrar(tester, (
      lugar: 1,
      antes: 1000,
      cambio: 16,
      despues: 1016,
    ));
    await pasar(tester, 450);
    await guardar(tester, clave, 'elo_gana_medio');
    await pasar(tester, 3000);
    await guardar(tester, clave, 'elo_gana_fin');
  });

  testWidgets('pierde', (tester) async {
    final clave = await mostrar(tester, (
      lugar: 2,
      antes: 40,
      cambio: -8,
      despues: 32,
    ));
    await pasar(tester, 3000);
    await guardar(tester, clave, 'elo_pierde');
  });

  testWidgets('helado gana', (tester) async {
    final clave = await mostrar(tester, (
      lugar: 1,
      antes: 1000,
      cambio: 16,
      despues: 1016,
    ), tema: TemaMapa.reinoHelado);
    await pasar(tester, 450);
    await guardar(tester, clave, 'elo_helado_gana_medio');
    await pasar(tester, 3000);
    await guardar(tester, clave, 'elo_helado_gana_fin');
  });

  testWidgets('helado pierde', (tester) async {
    final clave = await mostrar(tester, (
      lugar: 2,
      antes: 40,
      cambio: -8,
      despues: 32,
    ), tema: TemaMapa.reinoHelado);
    await pasar(tester, 3000);
    await guardar(tester, clave, 'elo_helado_pierde');
  });

  testWidgets('helado victoria', (tester) async {
    final clave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        home: Material(
          child: SingleChildScrollView(
            child: Center(
              child: RepaintBoundary(
                key: clave,
                child: Container(
                  width: 360,
                  color: const Color(0xFFFFF8E8),
                  padding: const EdgeInsets.all(12),
                  child: AlcanceTemaMapa(
                    tema: TemaMapa.reinoHelado,
                    child: PanelFinCompartido(
                      ganadores: const ['ana'],
                      usuario: 'ana',
                      puntos: const {'ana': 26, 'luis': 14},
                      jugadores: const ['ana', 'luis'],
                      meta: 26,
                      onVolver: () {},
                      resultadosElo: const {
                        'ana': (
                          lugar: 1,
                          antes: 1000,
                          cambio: 16,
                          despues: 1016,
                        ),
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await pasar(tester, 2900);
    await guardar(tester, clave, 'victoria_helado_medio');
    await pasar(tester, 4000);
    await guardar(tester, clave, 'victoria_helado_fin');
  });

  testWidgets('fuego', (tester) async {
    final gana = await mostrar(tester, (
      lugar: 1,
      antes: 1000,
      cambio: 16,
      despues: 1016,
    ), tema: TemaMapa.reinoDelFuego);
    await pasar(tester, 450);
    await guardar(tester, gana, 'elo_fuego_gana');
    await tester.pumpWidget(const SizedBox());

    final pierde = await mostrar(tester, (
      lugar: 2,
      antes: 40,
      cambio: -8,
      despues: 32,
    ), tema: TemaMapa.reinoDelFuego);
    await pasar(tester, 3000);
    await guardar(tester, pierde, 'elo_fuego_pierde');
  });

  testWidgets('fuego victoria', (tester) async {
    final clave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        home: Material(
          child: SingleChildScrollView(
            child: Center(
              child: RepaintBoundary(
                key: clave,
                child: Container(
                  width: 360,
                  color: const Color(0xFFFFF8E8),
                  padding: const EdgeInsets.all(12),
                  child: AlcanceTemaMapa(
                    tema: TemaMapa.reinoDelFuego,
                    child: PanelFinCompartido(
                      ganadores: const ['ana'],
                      usuario: 'ana',
                      puntos: const {'ana': 26, 'luis': 14},
                      jugadores: const ['ana', 'luis'],
                      meta: 26,
                      onVolver: () {},
                      resultadosElo: const {
                        'ana': (
                          lugar: 1,
                          antes: 1000,
                          cambio: 16,
                          despues: 1016,
                        ),
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await pasar(tester, 2900);
    await guardar(tester, clave, 'victoria_fuego_medio');
    await pasar(tester, 4000);
    await guardar(tester, clave, 'victoria_fuego_fin');
  });

  testWidgets('da igual', (tester) async {
    for (final (tema, nombre) in [
      (TemaMapa.reinoHelado, 'elo_igual_helado'),
      (TemaMapa.reinoDelFuego, 'elo_igual_fuego'),
    ]) {
      final clave = await mostrar(tester, (
        lugar: 2,
        antes: 500,
        cambio: 0,
        despues: 500,
      ), tema: tema);
      await pasar(tester, 600);
      await guardar(tester, clave, nombre);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('dulce victoria', (tester) async {
    final clave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        home: Material(
          child: SingleChildScrollView(
            child: Center(
              child: RepaintBoundary(
                key: clave,
                child: Container(
                  width: 360,
                  color: const Color(0xFFFFF8E8),
                  padding: const EdgeInsets.all(12),
                  child: AlcanceTemaMapa(
                    tema: TemaMapa.reinoDulce,
                    child: PanelFinCompartido(
                      ganadores: const ['ana'],
                      usuario: 'ana',
                      puntos: const {'ana': 26, 'luis': 14},
                      jugadores: const ['ana', 'luis'],
                      meta: 26,
                      onVolver: () {},
                      resultadosElo: const {
                        'ana': (
                          lugar: 1,
                          antes: 1000,
                          cambio: 16,
                          despues: 1016,
                        ),
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await pasar(tester, 2900);
    await guardar(tester, clave, 'victoria_dulce_medio');
    await pasar(tester, 4000);
    await guardar(tester, clave, 'victoria_dulce_fin');
  });

  testWidgets('dulce', (tester) async {
    for (final (cambio, nombre, ms) in [
      (16, 'elo_dulce_gana', 450),
      (-8, 'elo_dulce_pierde', 3000),
      (0, 'elo_dulce_igual', 600),
    ]) {
      final clave = await mostrar(tester, (
        lugar: 1,
        antes: 500,
        cambio: cambio,
        despues: 500 + cambio,
      ), tema: TemaMapa.reinoDulce);
      await pasar(tester, ms);
      await guardar(tester, clave, nombre);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('slime victoria', (tester) async {
    final clave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        home: Material(
          child: SingleChildScrollView(
            child: Center(
              child: RepaintBoundary(
                key: clave,
                child: Container(
                  width: 360,
                  color: const Color(0xFFFFF8E8),
                  padding: const EdgeInsets.all(12),
                  child: AlcanceTemaMapa(
                    tema: TemaMapa.reinoSlime,
                    child: PanelFinCompartido(
                      ganadores: const ['ana'],
                      usuario: 'ana',
                      puntos: const {'ana': 26, 'luis': 14},
                      jugadores: const ['ana', 'luis'],
                      meta: 26,
                      onVolver: () {},
                      resultadosElo: const {
                        'ana': (
                          lugar: 1,
                          antes: 1000,
                          cambio: 16,
                          despues: 1016,
                        ),
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await pasar(tester, 2900);
    await guardar(tester, clave, 'victoria_slime_medio');
    await pasar(tester, 4000);
    await guardar(tester, clave, 'victoria_slime_fin');
  });

  testWidgets('slime', (tester) async {
    for (final (cambio, nombre, ms) in [
      (16, 'elo_slime_gana', 450),
      (-8, 'elo_slime_pierde', 3000),
      (0, 'elo_slime_igual', 600),
    ]) {
      final clave = await mostrar(tester, (
        lugar: 1,
        antes: 500,
        cambio: cambio,
        despues: 500 + cambio,
      ), tema: TemaMapa.reinoSlime);
      await pasar(tester, ms);
      await guardar(tester, clave, nombre);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
