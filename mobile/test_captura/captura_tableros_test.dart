// Captura de los tableros al terminar la partida, para revisar el diseño (no
// es parte de las pruebas). Uso:
//   CAPTURAS=<carpeta> flutter test test_captura/captura_tableros_test.dart

import 'dart:io';
import 'dart:ui' as ui;

import 'package:brilliant_mobile/tableros_finales.dart';
import 'package:brilliant_mobile/tableros_rivales.dart';
import 'package:brilliantdart/mapa_uno.dart';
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

/// Un tablero casi lleno, con algunos huecos, distinto para cada semilla.
String tablero(int semilla) => [
  for (var i = 0; i < 49; i++)
    (i * 7 + semilla * 3) % 11 == 0 ? '0' : '${(i * semilla + i ~/ 7) % 6 + 1}',
].join();

void main() {
  setUpAll(() async {
    await _cargarFuente('Roboto', [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
      'Roboto-Black.ttf',
    ]);
    await _cargarFuente('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  testWidgets('tableros', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 900 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final clave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        home: Material(
          color: const Color(0xFFFFF8E8),
          child: SingleChildScrollView(
            child: RepaintBoundary(
              key: clave,
              child: Container(
                color: const Color(0xFFFFFCF2),
                padding: const EdgeInsets.all(16),
                child: TablerosFinales(
                  mapa: mapaUno,
                  tableros: {
                    'aaale': tablero(1),
                    'pepe': tablero(2),
                    'sofi': tablero(4),
                    'tito': tablero(5),
                  },
                  puestos: const [
                    (lugar: 1, jugador: 'aaale', puntos: 29, salio: false),
                    (lugar: 2, jugador: 'pepe', puntos: 28, salio: false),
                    (lugar: 3, jugador: 'sofi', puntos: 17, salio: false),
                    (lugar: 4, jugador: 'tito', puntos: 6, salio: true),
                  ],
                  usuario: 'aaale',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      final limite =
          clave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final imagen = await limite.toImage(pixelRatio: 2.5);
      final png = await imagen.toByteData(format: ui.ImageByteFormat.png);
      File(
        '${Platform.environment['CAPTURAS']}/tableros_finales.png',
      ).writeAsBytesSync(png!.buffer.asUint8List());
    });
  });

  testWidgets('rivales', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 700 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final clave = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'Roboto'),
        // Alrededor de todo, para que la ventana en grande salga en la foto.
        builder: (context, pantalla) =>
            RepaintBoundary(key: clave, child: pantalla),
        home: Scaffold(
          backgroundColor: const Color(0xFFCFE6F7),
          body: Column(
            children: [
              const SizedBox(height: 20),
              TablerosRivales(
                mapa: mapaUno,
                tableros: {
                  'pepe': tablero(2),
                  'sofi': tablero(4),
                  'tito': tablero(5),
                },
                puntos: const {'pepe': 12, 'sofi': 7},
                enPartida: const ['aaale', 'pepe', 'sofi'],
                ronda: 6,
              ),
            ],
          ),
        ),
      ),
    );
    Future<void> foto(String nombre) => tester.runAsync(() async {
      final limite =
          clave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final imagen = await limite.toImage(pixelRatio: 2);
      final png = await imagen.toByteData(format: ui.ImageByteFormat.png);
      File(
        '${Platform.environment['CAPTURAS']}/$nombre.png',
      ).writeAsBytesSync(png!.buffer.asUint8List());
    });
    await foto('rivales_tira');
    await tester.tap(find.byKey(const Key('rival-pepe')));
    await tester.pumpAndSettle();
    await foto('rivales_grande');
  });
}
