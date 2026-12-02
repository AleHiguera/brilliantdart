import 'dart:convert';

import 'package:brilliant_mobile/almacen_pestana.dart';
import 'package:brilliant_mobile/guardado_partida.dart';
import 'package:brilliant_mobile/inicio_sesion.dart';
import 'package:brilliant_mobile/latido_sesion.dart';
import 'package:brilliant_mobile/control_sonido.dart';
import 'package:brilliant_mobile/main.dart';
import 'package:brilliant_mobile/sonidos.dart';
import 'package:brilliant_mobile/partida_compartida.dart';
import 'package:brilliant_mobile/tabla_puntos_partida.dart';
import 'package:brilliant_mobile/servicio_auth.dart';
import 'package:brilliant_mobile/servicio_partidas.dart';
import 'package:brilliant_mobile/tableros_finales.dart' show TableroMini;
import 'package:brilliant_mobile/tableros_rivales.dart';
import 'package:brilliant_mobile/vigilante_sala.dart';
import 'package:brilliantdart/mapa.dart';
import 'package:brilliantdart/mapa_cuatro.dart';
import 'package:brilliantdart/mapa_uno.dart';
import 'package:brilliantdart/nombres_zonas.dart';
import 'package:brilliantdart/tablero.dart';
import 'package:brilliantdart/tipoo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../helpers.dart';

/// Servidor falso visto por «ana», en una partida que ya comenzó.
class ServidorFalso {
  final List<http.Request> peticiones = [];
  List<String> jugadores = ['ana', 'luis'];
  List<String> finalizados = [];
  List<int> miTablero = [];
  bool configurada = false;
  String anfitrion = 'ana';
  String? rechazoFinalizar;
  String? rechazoEstado;
  int ronda = 0;
  List<int> dadosRonda = [];
  List<String> jugaron = [];
  bool fallaTurno = false;
  Map<String, Map<String, int>> zonas = {};
  int meta = 26;
  bool terminada = false;
  List<String> ganadores = [];

  /// Mientras sea true ninguna petición llega: se cortó la red.
  bool sinRed = false;

  /// La sesión de la última partida que se abrió.
  late ServicioAuth auth;

  /// La pestaña del navegador: sobrevive a [nuevaSesion], como a recargar.
  final AlmacenEnMemoria almacen = AlmacenEnMemoria();

  bool porAbandono = false;
  String? rechazoUnirse;

  /// Lo que manda el servidor al terminar: el tablero final de cada uno.
  Map<String, String> tablerosFinales = {};

  /// Mientras se juega: cómo quedó el tablero de los demás en la ronda pasada.
  Map<String, String> tablerosEnJuego = {};

  /// El ELO de cada jugador y, al terminar, cómo le cambió a cada uno.
  Map<String, int> elos = {};
  Map<String, Object> resultadosElo = {};

  /// Los tableros que mandó ana, en orden (al finalizar y en cada turno).
  final List<String?> tablerosRecibidos = [];

  /// Lo que el servidor sacará en cada lanzamiento.
  List<List<int>> proximosDados = [
    [2, 6],
    [3, 4],
    [1, 5],
  ];

  /// El servidor lanza: una sola vez por ronda, para toda la partida.
  void lanzar() {
    configurada = true;
    dadosRonda = proximosDados[ronda];
    ronda++;
    jugaron = [];
  }

  Map<String, Object> get sala => {
    'ok': true,
    'mensaje': 'Sala.',
    'codigo': 'ABC234',
    'mapa': 1,
    'capacidad': 6,
    'anfitrion': anfitrion,
    'jugadores': jugadores,
    'listos': jugadores,
    'comenzada': true,
    'finalizados': finalizados,
    'configurada': configurada,
    'miTablero': miTablero,
    'ronda': ronda,
    'dados': dadosRonda,
    'jugaron': jugaron,
    'zonas': zonas,
    'meta': meta,
    'terminada': terminada,
    'ganadores': ganadores,
    'porAbandono': porAbandono,
    'tablerosFinales': tablerosFinales,
    'elos': elos,
    'resultadosElo': resultadosElo,
    'tablerosEnJuego': tablerosEnJuego,
  };

  Iterable<http.Request> de(String accion) =>
      peticiones.where((p) => p.url.path == '/api/partida/$accion');

  /// Igual que el servidor real: el primer envío de cada jugador es el que vale.
  http.Response _finalizar(http.Request peticion) {
    final rechazo = rechazoFinalizar;
    if (rechazo != null) return _json({'ok': false, 'mensaje': rechazo}, 409);
    tablerosRecibidos.add(peticion.bodyFields['tablero']);
    if (!finalizados.contains('ana')) {
      miTablero = peticion.bodyFields['numeros']!
          .split(',')
          .map(int.parse)
          .toList();
      finalizados = [...finalizados, 'ana'];
    }
    if (jugadores.every(finalizados.contains)) lanzar();
    return _json(sala, 200);
  }

  http.Response _terminarTurno(http.Request peticion) {
    if (fallaTurno) return _json({'ok': false, 'mensaje': 'Fallo.'}, 500);
    tablerosRecibidos.add(peticion.bodyFields['tablero']);
    final zona = peticion.bodyFields['zona'];
    if (zona != null) {
      (zonas[zona] ??= {}).putIfAbsent('ana', () => ronda);
    }
    jugaron = [...jugaron, 'ana'];
    if (jugadores.every(jugaron.contains)) lanzar();
    return _json(sala, 200);
  }

  http.Response _responder(http.Request peticion) {
    if (sinRed) throw http.ClientException('Sin red');
    peticiones.add(peticion);
    switch (peticion.url.path) {
      case '/api/partida/finalizar':
        return _finalizar(peticion);
      case '/api/partida/turno':
        return _terminarTurno(peticion);
      case '/api/partida/salir':
        return _json({'ok': true, 'mensaje': 'Saliste.'}, 200);
      case '/api/partida/unirse' when rechazoUnirse != null:
        return _json({'ok': false, 'mensaje': rechazoUnirse!}, 409);
    }
    final rechazo = rechazoEstado;
    return rechazo != null
        ? _json({'ok': false, 'mensaje': rechazo}, 409)
        : _json(sala, 200);
  }

  /// Abre la app como al recargar la página: con lo que haya en [almacen].
  ServicioAuth nuevaSesion() => auth = ServicioAuth(
    servidor: 'https://servidor:8443',
    almacen: almacen,
    cliente: MockClient((peticion) async => _responder(peticion)),
  );

  PartidaCompartida compartida() {
    nuevaSesion().sesion = const Sesion(
      usuario: 'ana',
      nombre: 'Ana',
      token: 'abc',
    );
    return PartidaCompartida(
      partidas: ServicioPartidas(auth),
      sala: SalaPartida.desdeJson(sala),
    );
  }
}

http.Response _json(Map<String, Object> datos, int codigo) =>
    http.Response.bytes(utf8.encode(jsonEncode(datos)), codigo);

/// Deja llegar la respuesta y, si trajo dados, termina su animación: mientras
/// giran la pantalla nunca se asienta.
Future<void> esperarServidor(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

/// Abre el tablero sobre un menú, como queda al venir de la sala.
Future<void> abrirTablero(
  WidgetTester tester,
  ServidorFalso servidor, {
  Mapa mapa = mapaUno,
  Tablero? tablero,
  Sonido? sonidoDados,
  Sonido? sonidoVictoria,
  Sonido? sonidoAplausos,
  Sonido? sonidoTristeza,
  Sonido? sonidoMonedas,
}) async {
  await tester.pumpWidget(
    const MaterialApp(home: Scaffold(body: Text('Menú'))),
  );
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(
        MaterialPageRoute<void>(
          builder: (_) => TableroPage(
            mapa: mapa,
            tablero: tablero,
            compartida: servidor.compartida(),
            sonidoDados: sonidoDados ?? SonidoFalso(),
            sonidoVictoria: sonidoVictoria ?? SonidoFalso(),
            sonidoAplausos: sonidoAplausos ?? SonidoFalso(),
            sonidoTristeza: sonidoTristeza ?? SonidoFalso(),
            sonidoMonedas: sonidoMonedas ?? SonidoFalso(),
          ),
        ),
      );
  await esperarServidor(tester);
}

/// Como [abrirTablero], pero bajo el latido de la sesión, como en la app: así
/// una desconexión lleva al inicio de sesión con su aviso.
Future<void> abrirTableroConSesion(
  WidgetTester tester,
  ServidorFalso servidor,
) async {
  final compartida = servidor.compartida();
  await tester.pumpWidget(
    MaterialApp(
      home: LatidoSesion(
        auth: servidor.auth,
        alPerderSesion: (_) {},
        alDesconectarse: (context, desconexion) =>
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute<void>(
                builder: (_) => InicioSesionPage(
                  auth: servidor.auth,
                  siguiente: (_) => const Text('Menú'),
                  aviso: desconexion.mensaje,
                ),
              ),
              (_) => false,
            ),
        child: const Scaffold(body: Text('Menú')),
      ),
    ),
  );
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(
        MaterialPageRoute<void>(
          builder: (_) => TableroPage(
            mapa: mapaUno,
            compartida: compartida,
            sonidoDados: SonidoFalso(),
            sonidoVictoria: SonidoFalso(),
            sonidoMonedas: SonidoFalso(),
          ),
        ),
      );
  await esperarServidor(tester);
}

Future<void> colocar(WidgetTester tester, List<int> numeros) async {
  for (var i = 0; i < numeros.length; i++) {
    final (fila, columna) = mapaUno.celdasIniciales[i];
    await tester.tap(find.byKey(Key('initial-cell-$fila-$columna')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('initial-value-${numeros[i]}')));
    await tester.pumpAndSettle();
  }
}

Future<void> tocarFinalizado(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Finalizado'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Finalizado'));
  await esperarServidor(tester);
}

Future<void> siguienteConsulta(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump(VigilanteSala.intervalo);
  await esperarServidor(tester);
}

Finder celdaCandidata() => find.byWidgetPredicate(
  (widget) =>
      widget.key is ValueKey<String> &&
      (widget.key! as ValueKey<String>).value.startsWith('candidate-cell-'),
);

/// Usa [ancla] y coloca el otro número en la primera celda posible.
Future<void> mover(WidgetTester tester, int ancla) async {
  await tester.ensureVisible(find.byKey(Key('anchor-option-$ancla')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('anchor-option-$ancla')));
  await tester.pumpAndSettle();
  await tester.tap(celdaCandidata().first);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('confirm-move-button')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('confirm-move-button')));
  await esperarServidor(tester);
}

Future<void> pasar(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('pass-turn-button')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('pass-turn-button')));
  await esperarServidor(tester);
}

/// Partida con ambos tableros listos y ya lanzada la primera ronda.
ServidorFalso enRonda() => ServidorFalso()
  ..finalizados = ['ana', 'luis']
  ..miTablero = orden
  ..lanzar();

Future<void> volverAtras(WidgetTester tester) async {
  await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
  await tester.pumpAndSettle();
}

Finder dados() => find.byKey(const Key('turn-panel'));

const List<int> orden = [1, 2, 3, 4, 5, 6];

void main() {
  group('Widgets: tablero individual en multijugador', () {
    testWidgets('Se ve Finalizado, no Comenzar, y sin dados', (tester) async {
      await abrirTablero(tester, ServidorFalso());

      expect(find.text('Finalizado'), findsOneWidget);
      expect(find.text('Comenzar'), findsNothing);
      expect(dados(), findsNothing);
    });

    testWidgets('Finalizado sigue desactivado con solo cinco números', (
      tester,
    ) async {
      final servidor = ServidorFalso();
      await abrirTablero(tester, servidor);

      await colocar(tester, orden.sublist(0, 5));
      await tester.ensureVisible(find.text('Finalizado'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finalizado'), warnIfMissed: false);
      await esperarServidor(tester);

      expect(find.text('5/6'), findsOneWidget);
      expect(servidor.de('finalizar'), isEmpty);
    });

    testWidgets('Los números respetan la regla de zona del juego', (
      tester,
    ) async {
      // En el Mapa 4 la (1, 5) es de un naranja del 4 al 6.
      await abrirTablero(tester, ServidorFalso(), mapa: mapaCuatro);

      await tester.tap(find.byKey(const Key('initial-cell-1-5')));
      await tester.pumpAndSettle();

      bool sePuedeElegir(int numero) =>
          tester
              .widget<InkWell>(find.byKey(Key('initial-value-$numero')))
              .onTap !=
          null;
      expect([1, 2, 3].where(sePuedeElegir), isEmpty);
      expect([4, 5, 6].every(sePuedeElegir), isTrue);
    });

    testWidgets('Recupera un tablero que usa zonas con límites', (
      tester,
    ) async {
      final servidor = ServidorFalso()
        ..finalizados = ['ana']
        ..miTablero = [6, 2, 3, 4, 5, 1];

      await abrirTablero(tester, servidor, mapa: mapaCuatro);

      expect(textoEn('initial-cell-1-5', '6'), findsOneWidget);
      expect(find.byKey(const Key('tablero-esperando')), findsOneWidget);
    });

    testWidgets('Envía el orden que eligió el jugador', (tester) async {
      final servidor = ServidorFalso();
      await abrirTablero(tester, servidor);

      await colocar(tester, orden);
      await tocarFinalizado(tester);

      expect(servidor.de('finalizar').single.bodyFields, {
        'codigo': 'ABC234',
        'numeros': '1,2,3,4,5,6',
        'tablero': servidor.tablerosRecibidos.single,
      });
    });

    testWidgets('Tras finalizar espera a los demás y no hay dados', (
      tester,
    ) async {
      await abrirTablero(tester, ServidorFalso());

      await colocar(tester, orden);
      await tocarFinalizado(tester);

      expect(find.byKey(const Key('tablero-esperando')), findsOneWidget);
      expect(find.text('Colocando sus números: @luis'), findsOneWidget);
      expect(dados(), findsNothing);
    });

    testWidgets('Tras finalizar ya no se pueden cambiar los números', (
      tester,
    ) async {
      await abrirTablero(tester, ServidorFalso());
      await colocar(tester, orden);
      await tocarFinalizado(tester);

      final (fila, columna) = mapaUno.celdasIniciales.first;
      await tester.tap(find.byKey(Key('initial-cell-$fila-$columna')));
      await tester.pumpAndSettle();

      expect(find.byType(SimpleDialog), findsNothing);
    });

    testWidgets('Si otro termina antes, igual se pueden colocar los números', (
      tester,
    ) async {
      final servidor = ServidorFalso();
      await abrirTablero(tester, servidor);

      servidor.finalizados = ['luis'];
      await siguienteConsulta(tester);

      expect(dados(), findsNothing);
      expect(find.text('Finalizado'), findsOneWidget);
      await colocar(tester, orden);
      expect(find.text('6/6'), findsOneWidget);
    });

    testWidgets('Los dados aparecen cuando terminó el último de los demás', (
      tester,
    ) async {
      final servidor = ServidorFalso();
      await abrirTablero(tester, servidor);
      await colocar(tester, orden);
      await tocarFinalizado(tester);

      servidor
        ..finalizados = ['ana', 'luis']
        ..lanzar();
      await siguienteConsulta(tester);

      expect(dados(), findsOneWidget);
      expect(find.byKey(const Key('tablero-esperando')), findsNothing);
      expect(textoEn('initial-cell-1-3', '1'), findsOneWidget);
    });

    testWidgets('Quien finaliza al último pasa directo a los dados', (
      tester,
    ) async {
      final servidor = ServidorFalso()..finalizados = ['luis'];
      await abrirTablero(tester, servidor);

      await colocar(tester, orden);
      await tocarFinalizado(tester);

      expect(dados(), findsOneWidget);
    });

    testWidgets('Si se va quien faltaba, los dados ya no esperan', (
      tester,
    ) async {
      final servidor = ServidorFalso();
      await abrirTablero(tester, servidor);
      await colocar(tester, orden);
      await tocarFinalizado(tester);

      servidor
        ..jugadores = ['ana']
        ..lanzar();
      await siguienteConsulta(tester);

      expect(dados(), findsOneWidget);
    });

    testWidgets(
      'Si falla el envío se muestra el motivo y se puede reintentar',
      (tester) async {
        final servidor = ServidorFalso()..rechazoFinalizar = 'Sin suerte.';
        await abrirTablero(tester, servidor);
        await colocar(tester, orden);

        await tocarFinalizado(tester);
        expect(find.text('Sin suerte.'), findsOneWidget);
        expect(find.byKey(const Key('tablero-esperando')), findsNothing);

        servidor.rechazoFinalizar = null;
        await tocarFinalizado(tester);
        expect(find.byKey(const Key('tablero-esperando')), findsOneWidget);
      },
    );

    testWidgets('Quien vuelve recupera los números que ya había finalizado', (
      tester,
    ) async {
      final servidor = ServidorFalso()
        ..finalizados = ['ana']
        ..miTablero = [6, 5, 4, 3, 2, 1];

      await abrirTablero(tester, servidor);

      for (var i = 0; i < 6; i++) {
        final (fila, columna) = mapaUno.celdasIniciales[i];
        expect(
          textoEn('initial-cell-$fila-$columna', '${servidor.miTablero[i]}'),
          findsOneWidget,
        );
      }
      expect(find.byKey(const Key('tablero-esperando')), findsOneWidget);
    });

    testWidgets('Quien vuelve con todos listos sigue con sus dados', (
      tester,
    ) async {
      await abrirTablero(tester, enRonda());

      expect(dados(), findsOneWidget);
    });

    testWidgets('Si la partida se cierra lo avisa y deja volver al menú', (
      tester,
    ) async {
      final servidor = ServidorFalso();
      await abrirTablero(tester, servidor);

      servidor.rechazoEstado = 'Esta partida ya no está disponible.';
      await siguienteConsulta(tester);

      expect(find.text('Esta partida ya no está disponible.'), findsOneWidget);
      expect(find.text('Finalizado'), findsNothing);
      // Perder la conexión desde aquí ya no sería abandonar.
      expect(servidor.auth.partidaEnCurso, isNull);

      await tester.tap(find.byKey(const Key('tablero-volver')));
      await tester.pumpAndSettle();
      expect(find.text('Menú'), findsOneWidget);
      expect(servidor.de('salir'), isEmpty);
    });

    testWidgets('Volver atrás pide confirmar; cancelar sigue en la partida', (
      tester,
    ) async {
      final servidor = ServidorFalso();
      await abrirTablero(tester, servidor);

      await volverAtras(tester);
      expect(
        find.text('Si sales, ya no podrás volver a esta partida.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.byType(TableroPage), findsOneWidget);
      expect(servidor.de('salir'), isEmpty);
    });

    testWidgets('Confirmar la salida avisa al servidor', (tester) async {
      final servidor = ServidorFalso();
      await abrirTablero(tester, servidor);

      await volverAtras(tester);
      // Aquí sale quien creó la sala, y eso no cierra nada para los demás.
      expect(
        find.text('Si sales, ya no podrás volver a esta partida.'),
        findsOneWidget,
      );
      expect(find.textContaining('se cierra'), findsNothing);
      await tester.tap(find.byKey(const Key('tablero-salir-confirmar')));
      await esperarServidor(tester);

      expect(servidor.de('salir'), hasLength(1));
      expect(find.text('Menú'), findsOneWidget);
    });

    testWidgets('El sistema lanza los dados del servidor, sin botón', (
      tester,
    ) async {
      final sonido = SonidoFalso();
      await abrirTablero(tester, enRonda(), sonidoDados: sonido);

      expect(find.byKey(const Key('roll-dice-button')), findsNothing);
      expect(find.text('Dado 1: 2'), findsOneWidget);
      expect(find.text('Dado 2: 6'), findsOneWidget);
      expect(sonido.reproducciones, 1);
    });

    testWidgets('Los dados quedan en el historial del jugador', (tester) async {
      await abrirTablero(tester, enRonda());

      await abrirHistorial(tester);
      comprobarFilaHistorial(tester, 1, (2, 6));
    });

    testWidgets('Una consulta no vuelve a lanzar los dados', (tester) async {
      final sonido = SonidoFalso();
      await abrirTablero(tester, enRonda(), sonidoDados: sonido);

      await siguienteConsulta(tester);
      await siguienteConsulta(tester);

      expect(sonido.reproducciones, 1);
      expect(find.text('Dado 1: 2'), findsOneWidget);
    });

    testWidgets('Se juega con el resultado compartido y se avisa la ronda', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);
      expect(find.byKey(const Key('anchor-option-2')), findsOneWidget);
      expect(find.byKey(const Key('anchor-option-6')), findsOneWidget);

      await mover(tester, 2);

      expect(servidor.de('turno').single.bodyFields, {
        'codigo': 'ABC234',
        'ronda': '1',
        'lleno': 'false',
        'tablero': servidor.tablerosRecibidos.last,
      });
    });

    testWidgets('Tras mover espera a los demás, sin más dados', (tester) async {
      await abrirTablero(tester, enRonda());

      await mover(tester, 2);

      expect(dados(), findsNothing);
      expect(find.text('Dados de la ronda 1: 2 y 6'), findsOneWidget);
      expect(find.text('Falta por jugar: @luis'), findsOneWidget);
    });

    testWidgets('Pasar el turno también termina la ronda del jugador', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);

      await pasar(tester);

      expect(servidor.de('turno'), hasLength(1));
      expect(find.byKey(const Key('ronda-esperando')), findsOneWidget);
    });

    testWidgets('La siguiente ronda llega cuando juegan los demás', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);
      await mover(tester, 2);

      servidor.lanzar();
      await siguienteConsulta(tester);

      expect(find.text('Dado 1: 3'), findsOneWidget);
      expect(find.text('Dado 2: 4'), findsOneWidget);
      expect(find.byKey(const Key('ronda-esperando')), findsNothing);
      await abrirHistorial(tester);
      comprobarFilaHistorial(tester, 2, (3, 4));
    });

    testWidgets('Quien juega al último recibe de inmediato la siguiente', (
      tester,
    ) async {
      final servidor = enRonda()..jugaron = ['luis'];
      await abrirTablero(tester, servidor);

      await mover(tester, 2);

      expect(find.text('Dado 1: 3'), findsOneWidget);
      expect(find.byKey(const Key('ronda-esperando')), findsNothing);
    });

    testWidgets('Si el aviso de la ronda falla se repite solo', (tester) async {
      final servidor = enRonda()..fallaTurno = true;
      await abrirTablero(tester, servidor);

      await mover(tester, 2);
      expect(find.byKey(const Key('ronda-esperando')), findsOneWidget);

      servidor.fallaTurno = false;
      await siguienteConsulta(tester);

      expect(servidor.de('turno').length, greaterThan(1));
      expect(servidor.jugaron, ['ana']);

      // Una vez recibido ya no se vuelve a avisar.
      final avisos = servidor.de('turno').length;
      await siguienteConsulta(tester);
      expect(servidor.de('turno'), hasLength(avisos));
    });

    testWidgets('Mientras faltan otros no llega ningún lanzamiento', (
      tester,
    ) async {
      final sonido = SonidoFalso();
      await abrirTablero(tester, enRonda(), sonidoDados: sonido);
      await mover(tester, 2);

      for (var i = 0; i < 3; i++) {
        await siguienteConsulta(tester);
      }

      expect(find.byKey(const Key('ronda-esperando')), findsOneWidget);
      expect(find.text('Dados de la ronda 1: 2 y 6'), findsOneWidget);
      expect(sonido.reproducciones, 1);
    });

    testWidgets('Quien espera no tiene cómo lanzar los dados', (tester) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);
      await mover(tester, 2);

      expect(find.byKey(const Key('roll-dice-button')), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      expect(servidor.de('turno'), hasLength(1));
    });

    testWidgets('El procedimiento se repite ronda tras ronda', (tester) async {
      final servidor = enRonda();
      final sonido = SonidoFalso();
      await abrirTablero(tester, servidor, sonidoDados: sonido);

      await mover(tester, 2);
      servidor.lanzar();
      await siguienteConsulta(tester);

      await pasar(tester);
      expect(find.text('Dados de la ronda 2: 3 y 4'), findsOneWidget);
      servidor.lanzar();
      await siguienteConsulta(tester);

      expect(find.text('Dado 1: 1'), findsOneWidget);
      expect(find.text('Dado 2: 5'), findsOneWidget);
      await mover(tester, 1);

      expect(servidor.de('turno').map((p) => p.bodyFields['ronda']), [
        '1',
        '2',
        '3',
      ]);
      expect(sonido.reproducciones, 3);
      await abrirHistorial(tester);
      comprobarFilaHistorial(tester, 2, (3, 4), accion: 'Turno pasado');
    });

    testWidgets('Una respuesta atrasada no regresa a la ronda anterior', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);
      await mover(tester, 2);
      servidor.lanzar();
      await siguienteConsulta(tester);

      servidor
        ..ronda = 1
        ..dadosRonda = [2, 6];
      await siguienteConsulta(tester);

      expect(find.text('Dado 1: 3'), findsOneWidget);
    });

    testWidgets('Si la partida se cierra durante la ronda lo avisa', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);

      servidor.rechazoEstado = 'Esta partida ya no está disponible.';
      await siguienteConsulta(tester);

      expect(find.text('Esta partida ya no está disponible.'), findsOneWidget);
      expect(dados(), findsNothing);

      await tester.ensureVisible(find.byKey(const Key('tablero-volver')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tablero-volver')));
      await tester.pumpAndSettle();
      expect(find.text('Menú'), findsOneWidget);
    });

    testWidgets('Salir durante la ronda pide confirmar y avisa al servidor', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);

      await volverAtras(tester);
      expect(find.byKey(const Key('tablero-salir-confirmar')), findsOneWidget);
      await tester.tap(find.byKey(const Key('tablero-salir-confirmar')));
      await esperarServidor(tester);

      expect(servidor.de('salir'), hasLength(1));
      expect(find.text('Menú'), findsOneWidget);
    });

    group('Al llenar el tablero', () {
      Future<ServidorFalso> llenar(WidgetTester tester) async {
        final servidor = enRonda()
          ..proximosDados = [
            [1, 3],
          ];
        servidor
          ..ronda = 0
          ..lanzar();
        await abrirTablero(tester, servidor, tablero: tableroCasiLleno());
        await mover(tester, 1);
        return servidor;
      }

      testWidgets('Avisa que ya no jugará más, pero la partida sigue', (
        tester,
      ) async {
        final sonido = SonidoFalso();
        final servidor = enRonda()
          ..proximosDados = [
            [1, 3],
          ];
        servidor
          ..ronda = 0
          ..lanzar();
        await abrirTablero(
          tester,
          servidor,
          tablero: tableroCasiLleno(),
          sonidoVictoria: sonido,
        );
        await mover(tester, 1);

        expect(servidor.de('turno').single.bodyFields['lleno'], 'true');
        expect(find.byKey(const Key('tablero-lleno')), findsOneWidget);
        expect(find.byKey(const Key('game-over-dialog')), findsNothing);
        expect(find.byKey(const Key('ronda-esperando')), findsNothing);
        expect(sonido.reproducciones, 0);
      });

      testWidgets('Avisa cuál zona completó con ese movimiento', (
        tester,
      ) async {
        final servidor = await llenar(tester);
        final zona = mapaUno.crearTablero().regiones.firstWhere(
          (region) => region.contieneCoordenada(3, 6),
        );

        expect(servidor.de('turno').single.bodyFields['zona'], '${zona.id}');
      });

      testWidgets('Si el aviso falla, al repetirlo incluye la misma zona', (
        tester,
      ) async {
        final servidor = enRonda()
          ..proximosDados = [
            [1, 3],
          ]
          ..fallaTurno = true;
        servidor
          ..ronda = 0
          ..lanzar();
        await abrirTablero(tester, servidor, tablero: tableroCasiLleno());
        await mover(tester, 1);

        servidor.fallaTurno = false;
        await siguienteConsulta(tester);

        final avisos = servidor.de('turno').toList();
        expect(avisos.length, greaterThan(1));
        expect(
          avisos.map((aviso) => aviso.bodyFields['zona']).toSet(),
          hasLength(1),
        );
        expect(avisos.first.bodyFields['zona'], isNotNull);
      });

      testWidgets('Salir con el tablero lleno pide confirmar y avisa', (
        tester,
      ) async {
        final servidor = await llenar(tester);

        await volverAtras(tester);
        await tester.tap(find.byKey(const Key('tablero-salir-confirmar')));
        await esperarServidor(tester);

        expect(servidor.de('salir'), hasLength(1));
        expect(find.text('Menú'), findsOneWidget);
        expect(find.byType(TableroPage), findsNothing);
      });
    });

    group('Movimientos individuales', () {
      int colocados(Tablero tablero) =>
          tablero.celdas.where((celda) => celda.valor != null).length;

      /// Sale el mismo [dados] de siempre para quien abra este tablero.
      ServidorFalso conDados(List<int> dados) => ServidorFalso()
        ..finalizados = ['ana', 'luis']
        ..miTablero = orden
        ..proximosDados = [dados]
        ..lanzar();

      testWidgets('Con los mismos dados cada jugador decide distinto', (
        tester,
      ) async {
        final deAna = mapaUno.crearTablero();
        await abrirTablero(tester, enRonda(), tablero: deAna);
        await mover(tester, 2);

        final deLuis = mapaUno.crearTablero();
        await abrirTablero(tester, enRonda(), tablero: deLuis);
        await mover(tester, 6);

        // Con ancla 2 se coloca el 6, y con ancla 6 se coloca el 2.
        bool hayDos(Tablero tablero, int valor) =>
            tablero.celdas.where((celda) => celda.valor == valor).length == 2;
        expect(hayDos(deAna, 6), isTrue);
        expect(hayDos(deAna, 2), isFalse);
        expect(hayDos(deLuis, 2), isTrue);
        expect(hayDos(deLuis, 6), isFalse);
      });

      testWidgets('El movimiento solo cuenta al confirmarlo', (tester) async {
        final servidor = enRonda();
        final tablero = mapaUno.crearTablero();
        await abrirTablero(tester, servidor, tablero: tablero);

        await tester.tap(find.byKey(const Key('anchor-option-2')));
        await tester.pumpAndSettle();
        await tester.tap(celdaCandidata().first);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('movement-summary')), findsOneWidget);
        expect(colocados(tablero), 6);
        expect(servidor.de('turno'), isEmpty);
      });

      testWidgets('Una posición que no es válida no hace nada', (tester) async {
        final tablero = mapaUno.crearTablero();
        await abrirTablero(tester, enRonda(), tablero: tablero);
        await tester.tap(find.byKey(const Key('anchor-option-2')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('board-cell-1-1')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('movement-summary')), findsNothing);
        expect(colocados(tablero), 6);
      });

      testWidgets('Un movimiento válido queda registrado en el tablero', (
        tester,
      ) async {
        final tablero = mapaUno.crearTablero();
        await abrirTablero(tester, enRonda(), tablero: tablero);

        await mover(tester, 2);

        expect(colocados(tablero), 7);
      });

      testWidgets('La opción es Saltar turno, no Pasar turno', (tester) async {
        await abrirTablero(tester, enRonda());

        expect(find.text('Saltar turno'), findsOneWidget);
        expect(find.text('Pasar turno'), findsNothing);
      });

      testWidgets('Saltar no coloca nada, completa el turno y espera', (
        tester,
      ) async {
        final servidor = enRonda();
        final tablero = mapaUno.crearTablero();
        await abrirTablero(tester, servidor, tablero: tablero);

        await pasar(tester);

        expect(colocados(tablero), 6);
        expect(servidor.de('turno').single.bodyFields, {
          'codigo': 'ABC234',
          'ronda': '1',
          'lleno': 'false',
          'tablero': servidor.tablerosRecibidos.last,
        });
        expect(find.text('Turno completado'), findsOneWidget);
        expect(find.text('Falta por jugar: @luis'), findsOneWidget);
        await abrirHistorial(tester);
        comprobarFilaHistorial(tester, 1, (2, 6), accion: 'Turno pasado');
      });

      testWidgets('Saltar no declara ninguna zona', (tester) async {
        final servidor = enRonda();
        await abrirTablero(tester, servidor, tablero: tableroCasiLleno());

        await pasar(tester);

        expect(
          servidor.de('turno').single.bodyFields.containsKey('zona'),
          isFalse,
        );
      });

      testWidgets('Un movimiento que no completa ninguna zona no la declara', (
        tester,
      ) async {
        final servidor = enRonda();
        await abrirTablero(tester, servidor);

        await mover(tester, 2);

        expect(
          servidor.de('turno').single.bodyFields.containsKey('zona'),
          isFalse,
        );
      });

      testWidgets('Saltar con una opción elegida la descarta', (tester) async {
        final tablero = mapaUno.crearTablero();
        await abrirTablero(tester, enRonda(), tablero: tablero);
        await tester.tap(find.byKey(const Key('anchor-option-2')));
        await tester.pumpAndSettle();

        await pasar(tester);

        expect(celdaCandidata(), findsNothing);
        expect(colocados(tablero), 6);
      });

      testWidgets('Quien no puede mover también puede saltar', (tester) async {
        final servidor = conDados([4, 6]);
        await abrirTablero(tester, servidor, tablero: tableroCasiLleno());

        expect(
          find.text('No se puede realizar ningún movimiento'),
          findsOneWidget,
        );
        expect(find.text('Saltar turno'), findsOneWidget);

        await pasar(tester);

        expect(servidor.de('turno'), hasLength(1));
        expect(find.byKey(const Key('ronda-esperando')), findsOneWidget);
      });

      testWidgets('Mientras espera ya no puede cambiar su decisión', (
        tester,
      ) async {
        final tablero = mapaUno.crearTablero();
        await abrirTablero(tester, enRonda(), tablero: tablero);
        await mover(tester, 2);

        expect(celdaCandidata(), findsNothing);
        expect(find.byKey(const Key('anchor-option-6')), findsNothing);
        expect(find.byKey(const Key('pass-turn-button')), findsNothing);
      });

      testWidgets('En una partida individual sigue siendo Pasar turno', (
        tester,
      ) async {
        await abrirTableroCasiLleno(tester, [(2, 6)]);
        await lanzarDados(tester);

        expect(find.text('Pasar turno'), findsOneWidget);
        expect(find.text('Saltar turno'), findsNothing);
      });
    });

    testWidgets('Si se va el anfitrión la partida sigue para los demás', (
      tester,
    ) async {
      final servidor = enRonda()
        ..anfitrion = 'luis'
        ..jugadores = ['ana', 'eva'];
      await abrirTablero(tester, servidor);
      await mover(tester, 2);

      servidor.lanzar();
      await siguienteConsulta(tester);

      expect(find.byKey(const Key('tablero-perdido')), findsNothing);
      expect(find.text('Dado 1: 3'), findsOneWidget);
    });

    group('Puntos en pantalla', () {
      /// La zona verde de la (4, 7), que es la que falta en tableroCasiLleno.
      final verde = mapaUno
          .crearTablero()
          .regiones
          .firstWhere((zona) => zona.contieneCoordenada(3, 6))
          .id;

      /// Tablero al que le falta un número; la zona ya la completaron [antes].
      Future<ServidorFalso> ultimaJugada(
        WidgetTester tester, {
        required Map<String, int> antes,
      }) async {
        final servidor = enRonda()
          ..proximosDados = [
            [1, 3],
            [1, 3],
          ]
          ..ronda = 0
          ..zonas = {'$verde': antes};
        servidor
          ..lanzar()
          ..lanzar();
        await abrirTablero(tester, servidor, tablero: tableroCasiLleno());
        await mover(tester, 1);
        return servidor;
      }

      testWidgets('Se ve la tabla de la partida, no la individual', (
        tester,
      ) async {
        await abrirTablero(tester, enRonda());

        expect(find.byKey(const Key('tabla-jugadores')), findsOneWidget);
        expect(find.byKey(const Key('tabla-zonas')), findsOneWidget);
        expect(find.byKey(const Key('score-table')), findsNothing);
      });

      testWidgets('También se ve mientras se colocan los números', (
        tester,
      ) async {
        await abrirTablero(tester, ServidorFalso());

        expect(find.byKey(const Key('tabla-jugadores')), findsOneWidget);
      });

      testWidgets('Una partida individual conserva su tabla', (tester) async {
        await tester.pumpWidget(const MaterialApp(home: TableroPage()));

        expect(find.byKey(const Key('score-table')), findsOneWidget);
        expect(find.byKey(const Key('tabla-jugadores')), findsNothing);
      });

      testWidgets('Los puntos llegan del registro del servidor', (
        tester,
      ) async {
        final servidor = enRonda();
        await abrirTablero(tester, servidor);

        servidor.zonas = {
          '$verde': {'luis': 1},
        };
        await siguienteConsulta(tester);

        expect(
          find.descendant(
            of: find.byKey(const Key('puntos-luis')),
            matching: find.text('4 pts'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('Con el tablero lleno se ven los puntos por lugar', (
        tester,
      ) async {
        await ultimaJugada(tester, antes: {'luis': 1});

        // El verde vale 4, 3 y 2: llegó segundo a la única zona registrada.
        expect(find.text('Tus puntos: 3'), findsOneWidget);
        expect(find.byKey(const Key('game-finished-panel')), findsNothing);
      });

      testWidgets('Los puntos propios se ven aunque el aviso no haya llegado', (
        tester,
      ) async {
        final servidor = enRonda()
          ..proximosDados = [
            [1, 3],
          ]
          ..ronda = 0
          ..fallaTurno = true;
        servidor.lanzar();
        await abrirTablero(tester, servidor, tablero: tableroCasiLleno());

        await mover(tester, 1);

        expect(servidor.zonas, isEmpty);
        expect(find.text('Tus puntos: 4'), findsOneWidget);
      });

      testWidgets('En un celular se juega con la tabla sin desbordes', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final servidor = enRonda()
          ..jugadores = [
            'ana',
            'un_usuario_con_nombre_muy_largo_de_verdad',
            'c',
            'd',
            'e',
            'f',
          ]
          ..zonas = {
            '$verde': {'c': 1, 'd': 1},
          };

        await abrirTablero(tester, servidor);

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('tabla-zonas')), findsOneWidget);
      });
    });

    group('Fin de la partida', () {
      /// La zona amarilla del Mapa 1, que vale 8, 6 y 4.
      final amarilla = mapaUno.crearTablero().regiones.first.id;

      /// Partida que el servidor da por terminada mientras ana espera.
      Future<ServidorFalso> terminar(
        WidgetTester tester, {
        required List<String> ganadores,
        required Map<String, int> amarillos,
        int meta = 26,
        SonidoFalso? sonido,
        Map<String, String> tableros = const {},
        List<String>? jugadores,
      }) async {
        final servidor = enRonda()..meta = meta;
        if (jugadores != null) servidor.jugadores = jugadores;
        await abrirTablero(tester, servidor, sonidoVictoria: sonido);
        await mover(tester, 2);

        servidor
          ..zonas = {'$amarilla': amarillos}
          ..terminada = true
          ..ganadores = ganadores
          ..tablerosFinales = tableros;
        await siguienteConsulta(tester);
        return servidor;
      }

      Finder enPuesto(String jugador, String texto) => find.descendant(
        of: find.byKey(Key('clasificacion-$jugador')),
        matching: find.text(texto),
      );

      testWidgets('La clasificación ordena a todos de mayor a menor', (
        tester,
      ) async {
        final servidor = enRonda()
          ..jugadores = ['ana', 'luis', 'eva', 'sol']
          ..meta = 8;
        await abrirTablero(tester, servidor);
        await mover(tester, 2);
        servidor
          ..zonas = {
            '$amarilla': {'luis': 1, 'eva': 2, 'ana': 3},
          }
          ..terminada = true
          ..ganadores = ['luis'];
        await siguienteConsulta(tester);

        final orden = ['luis', 'eva', 'ana', 'sol']
            .map(
              (jugador) => tester
                  .getTopLeft(find.byKey(Key('clasificacion-$jugador')))
                  .dy,
            )
            .toList();
        expect(orden, [...orden]..sort());
        expect(enPuesto('luis', '1.º'), findsOneWidget);
        expect(enPuesto('eva', '2.º'), findsOneWidget);
        expect(enPuesto('ana', '3.er'), findsOneWidget);
        expect(enPuesto('ana', '@ana (tú)'), findsOneWidget);
        expect(enPuesto('sol', '4.º'), findsOneWidget);
        expect(enPuesto('sol', '0 pts'), findsOneWidget);
        expect(find.text('Quedaste en 3.er lugar'), findsOneWidget);
      });

      testWidgets('Los empatados comparten el lugar y se nota el empate', (
        tester,
      ) async {
        final servidor = enRonda()
          ..jugadores = ['ana', 'luis', 'eva']
          ..meta = 8;
        await abrirTablero(tester, servidor);
        await mover(tester, 2);
        servidor
          ..zonas = {
            '$amarilla': {'luis': 1, 'eva': 2, 'ana': 2},
          }
          ..terminada = true
          ..ganadores = ['luis'];
        await siguienteConsulta(tester);

        expect(enPuesto('luis', '1.º'), findsOneWidget);
        expect(enPuesto('ana', '2.º (empate)'), findsOneWidget);
        expect(enPuesto('eva', '2.º (empate)'), findsOneWidget);
        expect(find.text('Quedaste en 2.º lugar'), findsOneWidget);
      });

      testWidgets('Quien salió sigue en la clasificación con sus puntos', (
        tester,
      ) async {
        final servidor = enRonda()..meta = 8;
        await abrirTablero(tester, servidor);
        await mover(tester, 2);
        servidor
          ..jugadores = ['ana']
          ..zonas = {
            '$amarilla': {'luis': 1},
          }
          ..terminada = true
          ..ganadores = ['luis'];
        await siguienteConsulta(tester);

        expect(enPuesto('luis', '@luis (salió)'), findsOneWidget);
        expect(enPuesto('luis', '8 pts'), findsOneWidget);
        expect(enPuesto('ana', '2.º'), findsOneWidget);
      });

      testWidgets('Durante la partida se ve la meta', (tester) async {
        await abrirTablero(tester, enRonda()..meta = 22);

        expect(find.text('Meta: 22 puntos'), findsOneWidget);
      });

      testWidgets('Quien gana lo ve y suena la victoria', (tester) async {
        final sonido = SonidoFalso();
        await terminar(
          tester,
          ganadores: ['ana'],
          amarillos: {'ana': 1},
          meta: 8,
          sonido: sonido,
        );

        expect(find.text('¡Ganaste!'), findsOneWidget);
        expect(find.text('Ganó @ana (tú) con 8 puntos'), findsOneWidget);
        expect(find.text('Se alcanzó la meta de 8 puntos.'), findsOneWidget);
        expect(sonido.reproducciones, 1);
      });

      testWidgets('Los demás ven quién ganó, sin sonido de victoria', (
        tester,
      ) async {
        final sonido = SonidoFalso();
        await terminar(
          tester,
          ganadores: ['luis'],
          amarillos: {'luis': 1, 'ana': 2},
          meta: 8,
          sonido: sonido,
        );

        expect(find.text('Quedaste en 2.º lugar'), findsOneWidget);
        expect(find.text('Ganó @luis con 8 puntos'), findsOneWidget);
        expect(find.text('Tus puntos: 6'), findsOneWidget);
        expect(sonido.reproducciones, 0);
      });

      testWidgets('Un empate en puntos se muestra como triunfo compartido', (
        tester,
      ) async {
        await terminar(
          tester,
          ganadores: ['ana', 'luis'],
          amarillos: {'ana': 1, 'luis': 1},
          meta: 8,
        );

        expect(find.text('¡Empataste en primer lugar!'), findsOneWidget);
        expect(
          find.text('Ganaron @ana (tú) y @luis con 8 puntos'),
          findsOneWidget,
        );
      });

      testWidgets('Si nadie llegó a la meta se explica el motivo', (
        tester,
      ) async {
        await terminar(tester, ganadores: ['luis'], amarillos: {'luis': 1});

        expect(
          find.text(
            'Nadie llegó a la meta de 26 puntos: todos llenaron su tablero.',
          ),
          findsOneWidget,
        );
      });

      testWidgets('Terminada, ya no hay dados ni se espera la ronda', (
        tester,
      ) async {
        final servidor = await terminar(
          tester,
          ganadores: ['luis'],
          amarillos: {'luis': 1},
        );
        final consultas = servidor.de('estado').length;

        await siguienteConsulta(tester);

        expect(dados(), findsNothing);
        expect(find.byKey(const Key('ronda-esperando')), findsNothing);
        expect(servidor.de('estado'), hasLength(consultas));
      });

      testWidgets('Volver al menú no pide confirmar y avisa al servidor', (
        tester,
      ) async {
        final servidor = await terminar(
          tester,
          ganadores: ['luis'],
          amarillos: {'luis': 1},
        );

        await tester.ensureVisible(find.byKey(const Key('fin-volver')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('fin-volver')));
        await esperarServidor(tester);

        expect(find.byKey(const Key('tablero-salir-confirmar')), findsNothing);
        expect(servidor.de('salir'), hasLength(1));
        expect(find.text('Menú'), findsOneWidget);
      });

      testWidgets('Quien vuelve a una partida terminada ve el final', (
        tester,
      ) async {
        final servidor = enRonda()
          ..terminada = true
          ..ganadores = ['luis']
          ..zonas = {
            '$amarilla': {'luis': 1},
          };

        await abrirTablero(tester, servidor);

        expect(find.byKey(const Key('fin-compartido')), findsOneWidget);
        expect(dados(), findsNothing);
      });

      testWidgets('La pantalla final cabe en un celular', (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await terminar(
          tester,
          ganadores: ['ana', 'un_usuario_con_nombre_muy_largo_de_verdad'],
          amarillos: {'ana': 1, 'un_usuario_con_nombre_muy_largo_de_verdad': 1},
        );

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('fin-compartido')), findsOneWidget);
      });

      testWidgets('Al terminar se ven los tableros de todos, el mío incluido', (
        tester,
      ) async {
        final deAna = '1${'0' * 48}';
        final deLuis = '6${'0' * 48}';
        await terminar(
          tester,
          ganadores: ['luis'],
          amarillos: {'luis': 1},
          tableros: {'ana': deAna, 'luis': deLuis},
        );

        await tester.ensureVisible(find.byKey(const Key('tableros-finales')));
        await tester.pumpAndSettle();
        final luis = find.byKey(const Key('tablero-final-luis'));
        final ana = find.byKey(const Key('tablero-final-ana'));
        expect(luis, findsOneWidget);
        expect(ana, findsOneWidget);
        expect(
          find.descendant(of: ana, matching: find.text('@ana (tú)')),
          findsOneWidget,
        );
        // Primero quien ganó, como en la clasificación.
        expect(
          tester.getTopLeft(luis).dx < tester.getTopLeft(ana).dx ||
              tester.getTopLeft(luis).dy < tester.getTopLeft(ana).dy,
          isTrue,
        );
        // Cada tablero con sus números.
        expect(
          find.descendant(of: luis, matching: find.text('6')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: ana, matching: find.text('1')),
          findsOneWidget,
        );
      });

      testWidgets('Los tableros van debajo de Volver al menú', (tester) async {
        await terminar(
          tester,
          ganadores: ['luis'],
          amarillos: {'luis': 1},
          tableros: {'ana': '0' * 49, 'luis': '0' * 49},
        );

        expect(
          tester.getTopLeft(find.byKey(const Key('tableros-finales'))).dy,
          greaterThan(
            tester.getTopLeft(find.byKey(const Key('fin-volver'))).dy,
          ),
        );
      });

      testWidgets('Durante la partida se ve el ELO de cada jugador', (
        tester,
      ) async {
        final servidor = enRonda()..elos = {'ana': 1000, 'luis': 1032};
        await abrirTablero(tester, servidor);

        expect(
          find.descendant(
            of: find.byKey(const Key('puntos-ana')),
            matching: find.text('ELO 1000'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('puntos-luis')),
            matching: find.text('ELO 1032'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('Al terminar se ve el ELO de antes, el cambio y el nuevo', (
        tester,
      ) async {
        final servidor = enRonda()
          ..terminada = true
          ..ganadores = ['ana']
          ..zonas = {
            '$amarilla': {'ana': 1},
          }
          ..resultadosElo = {
            'ana': {'lugar': 1, 'antes': 1000, 'cambio': 17, 'despues': 1017},
            'luis': {'lugar': 2, 'antes': 1032, 'cambio': -17, 'despues': 1015},
          };
        await abrirTablero(tester, servidor);

        await tester.ensureVisible(find.byKey(const Key('elo-luis')));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byKey(const Key('elo-ana')),
            matching: find.text('1000 → 1017'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('elo-luis')),
            matching: find.text('−17'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('Al terminar, mi ELO de la sesión pasa a ser el nuevo', (
        tester,
      ) async {
        final servidor = enRonda()
          ..terminada = true
          ..ganadores = ['ana']
          ..resultadosElo = {
            'ana': {'lugar': 1, 'antes': 1000, 'cambio': 16, 'despues': 1016},
            'luis': {'lugar': 2, 'antes': 1000, 'cambio': -16, 'despues': 984},
          };
        await abrirTablero(tester, servidor);
        await siguienteConsulta(tester);

        expect(servidor.auth.elo.value, 1016);
      });

      group('Monedas al ganar ELO', () {
        ServidorFalso terminadaCon(int miCambio) => enRonda()
          ..terminada = true
          ..ganadores = [miCambio >= 0 ? 'ana' : 'luis']
          ..resultadosElo = {
            'ana': {
              'lugar': miCambio >= 0 ? 1 : 2,
              'antes': 1000,
              'cambio': miCambio,
              'despues': 1000 + miCambio,
            },
            'luis': {
              'lugar': miCambio >= 0 ? 2 : 1,
              'antes': 1000,
              'cambio': -miCambio,
              'despues': 1000 - miCambio,
            },
          };

        testWidgets('Si gané ELO suenan las monedas', (tester) async {
          final monedas = SonidoFalso();
          await abrirTablero(tester, terminadaCon(16), sonidoMonedas: monedas);
          await siguienteConsulta(tester);

          expect(monedas.reproducciones, 1);
        });

        testWidgets('Suenan una sola vez aunque se siga consultando', (
          tester,
        ) async {
          final monedas = SonidoFalso();
          await abrirTablero(tester, terminadaCon(16), sonidoMonedas: monedas);
          await siguienteConsulta(tester);
          await siguienteConsulta(tester);
          await siguienteConsulta(tester);

          expect(monedas.reproducciones, 1);
        });

        testWidgets('Si perdí ELO no suenan', (tester) async {
          final monedas = SonidoFalso();
          await abrirTablero(tester, terminadaCon(-16), sonidoMonedas: monedas);
          await siguienteConsulta(tester);

          expect(monedas.reproducciones, 0);
        });

        testWidgets('Si quedé igual no suenan', (tester) async {
          final monedas = SonidoFalso();
          await abrirTablero(tester, terminadaCon(0), sonidoMonedas: monedas);
          await siguienteConsulta(tester);

          expect(monedas.reproducciones, 0);
        });

        testWidgets('Sin resultados de ELO (servidor anterior) no suenan', (
          tester,
        ) async {
          final monedas = SonidoFalso();
          final servidor = enRonda()
            ..terminada = true
            ..ganadores = ['ana'];
          await abrirTablero(tester, servidor, sonidoMonedas: monedas);
          await siguienteConsulta(tester);

          expect(monedas.reproducciones, 0);
        });

        testWidgets('Suenan después de la victoria, sin encimarse', (
          tester,
        ) async {
          final orden = <String>[];
          await abrirTablero(
            tester,
            terminadaCon(16),
            sonidoVictoria: SonidoQueAvisa(() => orden.add('victoria')),
            sonidoMonedas: SonidoQueAvisa(() => orden.add('monedas')),
          );
          await siguienteConsulta(tester);
          await siguienteConsulta(tester);

          expect(orden, ['victoria', 'monedas']);
        });

        testWidgets('Con el silencio activado no suenan', (tester) async {
          final control = ControlSonido()..value = true;
          final monedas = SonidoFalso();
          await tester.pumpWidget(
            MaterialApp(
              home: TableroPage(
                compartida: terminadaCon(16).compartida(),
                controlSonido: control,
                sonidoDados: SonidoFalso(),
                sonidoVictoria: SonidoFalso(),
                sonidoAplausos: SonidoFalso(),
                sonidoTristeza: SonidoFalso(),
                sonidoMonedas: monedas,
              ),
            ),
          );
          await esperarServidor(tester);
          await siguienteConsulta(tester);

          expect(monedas.reproducciones, 0);
        });

        testWidgets('Al terminar se ve la animación de mi ELO', (tester) async {
          await abrirTablero(tester, terminadaCon(16));
          await siguienteConsulta(tester);

          expect(find.byKey(const Key('celebracion-elo')), findsOneWidget);
          expect(find.byKey(const Key('elo-subio')), findsOneWidget);
        });
      });

      testWidgets('Sin tableros del servidor solo se ve la clasificación', (
        tester,
      ) async {
        await terminar(tester, ganadores: ['luis'], amarillos: {'luis': 1});

        expect(find.byKey(const Key('fin-compartido')), findsOneWidget);
        expect(find.byKey(const Key('tableros-finales')), findsNothing);
      });

      testWidgets('Con seis tableros la pantalla final cabe en un celular', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final jugadores = [
          'ana',
          'luis',
          'eva',
          'sol',
          'leo',
          'un_nombre_largo',
        ];

        await terminar(
          tester,
          ganadores: ['luis'],
          amarillos: {'luis': 1},
          jugadores: jugadores,
          tableros: {for (final j in jugadores) j: '123456${'0' * 43}'},
        );
        await tester.ensureVisible(find.byKey(const Key('tableros-finales')));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        for (final jugador in jugadores) {
          expect(find.byKey(Key('tablero-final-$jugador')), findsOneWidget);
        }
      });

      testWidgets('Cada turno manda al servidor cómo quedó el tablero', (
        tester,
      ) async {
        final servidor = enRonda();
        await abrirTablero(tester, servidor);
        await mover(tester, 2);

        final tablero = servidor.tablerosRecibidos.last!;
        expect(tablero, hasLength(49));
        // Los seis iniciales más el número que se acaba de poner.
        expect(tablero.replaceAll('0', ''), hasLength(7));
        for (final (i, (fila, columna)) in mapaUno.celdasIniciales.indexed) {
          expect(tablero[(fila - 1) * 7 + columna - 1], '${orden[i]}');
        }
      });

      testWidgets('Pasar el turno también manda el tablero', (tester) async {
        final servidor = enRonda();
        await abrirTablero(tester, servidor);
        await pasar(tester);

        // Sin mover, solo están los seis números iniciales.
        final tablero = servidor.tablerosRecibidos.last!;
        expect(tablero, hasLength(49));
        expect(tablero.replaceAll('0', ''), hasLength(6));
      });
    });

    testWidgets('Sin multijugador sigue siendo Comenzar', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: TableroPage()));

      expect(find.text('Comenzar'), findsOneWidget);
      expect(find.text('Finalizado'), findsNothing);
    });

    testWidgets('La espera cabe en un celular', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final servidor = ServidorFalso()
        ..finalizados = ['ana']
        ..miTablero = orden
        ..jugadores = [
          'ana',
          'un_usuario_con_nombre_muy_largo_de_verdad',
          'c',
          'd',
          'e',
          'f',
        ];

      await abrirTablero(tester, servidor);

      expect(find.byKey(const Key('tablero-pendientes')), findsOneWidget);
    });
  });

  group('Widgets: desconexión durante la partida', () {
    Finder avisoDeAbandono() => find.descendant(
      of: find.byKey(const Key('login-aviso')),
      matching: find.textContaining('cuenta como abandono'),
    );

    testWidgets('Sin red unos segundos sale de la partida como abandono', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTableroConSesion(tester, servidor);
      expect(dados(), findsOneWidget);

      servidor.sinRed = true;
      for (var i = 0; i < 3; i++) {
        await siguienteConsulta(tester);
      }

      expect(find.byType(TableroPage), findsNothing);
      expect(find.text('Inicia sesión'), findsOneWidget);
      expect(avisoDeAbandono(), findsOneWidget);
      expect(servidor.auth.sesion, isNull);
    });

    testWidgets('Tampoco queda un error rojo de conexión', (tester) async {
      final servidor = enRonda();
      await abrirTableroConSesion(tester, servidor);

      servidor.sinRed = true;
      for (var i = 0; i < 3; i++) {
        await siguienteConsulta(tester);
      }

      expect(find.textContaining('No se pudo conectar'), findsNothing);
      expect(find.byKey(const Key('multijugador-error')), findsNothing);
      expect(find.byKey(const Key('login-error')), findsNothing);
    });

    testWidgets('Un tropiezo de la red no saca de la partida', (tester) async {
      final servidor = enRonda();
      await abrirTableroConSesion(tester, servidor);

      // Una consulta deja correr el reloj lo suficiente para fallar dos veces.
      servidor.sinRed = true;
      await siguienteConsulta(tester);
      expect(servidor.auth.conexion.fallosSeguidos, 2);
      servidor.sinRed = false;
      await siguienteConsulta(tester);

      expect(find.byType(TableroPage), findsOneWidget);
      expect(dados(), findsOneWidget);
      expect(servidor.auth.sesion, isNotNull);
    });

    testWidgets('También mientras se colocan los números iniciales', (
      tester,
    ) async {
      final servidor = ServidorFalso();
      await abrirTableroConSesion(tester, servidor);

      servidor.sinRed = true;
      for (var i = 0; i < 3; i++) {
        await siguienteConsulta(tester);
      }

      expect(avisoDeAbandono(), findsOneWidget);
    });

    testWidgets('Con la partida ya terminada no es abandono', (tester) async {
      final servidor = enRonda()
        ..terminada = true
        ..ganadores = ['luis'];
      await abrirTableroConSesion(tester, servidor);
      expect(find.byKey(const Key('fin-compartido')), findsOneWidget);

      servidor.sinRed = true;
      await tester.pump(LatidoSesion.intervalo);
      await esperarServidor(tester);
      for (var i = 0; i < 2; i++) {
        await tester.pump(LatidoSesion.reintento);
        await esperarServidor(tester);
      }

      expect(find.text('Inicia sesión'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('login-aviso')),
          matching: find.textContaining('No hay conexión con el servidor.'),
        ),
        findsOneWidget,
      );
      expect(avisoDeAbandono(), findsNothing);
    });
  });

  group('Widgets: recargar la página en plena partida', () {
    /// Una celda que no es inicial (desde 0, como el tablero), para un número
    /// puesto con los dados. Las celdas iniciales y la pantalla cuentan desde 1.
    (int, int) celdaLibre() {
      for (var fila = 0; fila < Tablero.filas; fila++) {
        for (var columna = 0; columna < Tablero.columnas; columna++) {
          if (!mapaUno.celdasIniciales.contains((fila + 1, columna + 1))) {
            return (fila, columna);
          }
        }
      }
      throw StateError('Sin celdas libres');
    }

    /// Lo que quedó en la pestaña antes de recargar: la sesión de «ana»,
    /// jugando la partida ABC234.
    void enLaPestana(ServidorFalso servidor) {
      servidor.nuevaSesion()
        ..sesion = const Sesion(usuario: 'ana', nombre: 'Ana', token: 'abc')
        ..partidaEnCurso = 'ABC234';
    }

    /// Recarga: la app arranca de cero con lo guardado.
    Future<void> recargar(WidgetTester tester, ServidorFalso servidor) async {
      await tester.pumpWidget(BrilliantApp(auth: servidor.nuevaSesion()));
      await esperarServidor(tester);
      await esperarServidor(tester);
    }

    testWidgets('Vuelve sola al tablero de la partida', (tester) async {
      final servidor = enRonda();
      enLaPestana(servidor);

      await recargar(tester, servidor);

      expect(find.byType(TableroPage), findsOneWidget);
      expect(find.text('Inicia sesión'), findsNothing);
      expect(servidor.de('unirse'), hasLength(1));
    });

    testWidgets('Vuelven los números ya puestos y el turno ya jugado', (
      tester,
    ) async {
      final servidor = enRonda();
      enLaPestana(servidor);
      final (fila, columna) = celdaLibre();
      final tablero = mapaUno.crearTablero();
      for (final (i, (f, c)) in mapaUno.celdasIniciales.indexed) {
        tablero.colocarDato(f - 1, c - 1, orden[i]);
      }
      tablero.colocarDato(fila, columna, 4);
      GuardadoPartida(servidor.almacen, 'ABC234')
        ..guardarCeldas(tablero)
        ..guardarTurno((ronda: 1, tableroLleno: false, zona: null));
      servidor.jugaron = ['ana'];

      await recargar(tester, servidor);

      expect(
        textoEn('board-cell-${fila + 1}-${columna + 1}', '4'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('ronda-esperando')), findsOneWidget);
      expect(dados(), findsNothing);
    });

    testWidgets('Si el aviso del turno no había llegado, se repite', (
      tester,
    ) async {
      final servidor = enRonda();
      enLaPestana(servidor);
      GuardadoPartida(
        servidor.almacen,
        'ABC234',
      ).guardarTurno((ronda: 1, tableroLleno: false, zona: 3));

      await recargar(tester, servidor);
      await siguienteConsulta(tester);

      expect(servidor.de('turno'), isNotEmpty);
      expect(servidor.de('turno').last.bodyFields['zona'], '3');
    });

    testWidgets('Si ya lo sacaron, lo explica y se queda en el menú', (
      tester,
    ) async {
      final servidor = enRonda()..rechazoUnirse = 'Te sacaron por inactividad.';
      enLaPestana(servidor);

      await recargar(tester, servidor);

      expect(
        textoEn('reanudar-aviso', 'Te sacaron por inactividad.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      expect(find.text('Elige tu mapa'), findsOneWidget);
      expect(find.byType(TableroPage), findsNothing);
      expect(servidor.auth.partidaEnCurso, isNull);
    });

    testWidgets('Sin partida guardada, recargar deja en el menú', (
      tester,
    ) async {
      final servidor = enRonda();
      servidor.nuevaSesion().sesion = const Sesion(
        usuario: 'ana',
        nombre: 'Ana',
        token: 'abc',
      );

      await recargar(tester, servidor);

      expect(find.text('Elige tu mapa'), findsOneWidget);
      expect(servidor.de('unirse'), isEmpty);
    });

    testWidgets('Al mover, el tablero queda guardado en la pestaña', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);

      await mover(tester, 2);

      final recuperado = mapaUno.crearTablero();
      expect(
        GuardadoPartida(servidor.almacen, 'ABC234').restaurarCeldas(recuperado),
        isTrue,
      );
      expect(recuperado.celdas.where((c) => c.valor != null), hasLength(7));
    });
  });

  group('Widgets: inactividad y abandono', () {
    testWidgets('Si el servidor lo sacó por inactividad, lo dice', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);

      servidor.rechazoEstado = 'Te sacaron por inactividad.';
      await siguienteConsulta(tester);

      expect(find.text('Te sacaron por inactividad.'), findsOneWidget);
      expect(find.byKey(const Key('tablero-volver')), findsOneWidget);
    });

    testWidgets('Quien queda solo ve que ganó por abandono', (tester) async {
      final servidor = enRonda()
        ..jugadores = ['ana']
        ..zonas = {
          '1': {'luis': 1},
        }
        ..terminada = true
        ..porAbandono = true
        ..ganadores = ['ana'];

      await abrirTablero(tester, servidor);

      expect(find.text('¡Ganaste!'), findsOneWidget);
      expect(
        find.text(
          'Ganaste por abandono: los demás jugadores salieron de la partida.',
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('clasificacion-ganadores')),
          matching: find.text('@ana (tú)'),
        ),
        findsOneWidget,
      );
    });
  });

  group('Widgets: reglas en multijugador', () {
    testWidgets('Se ven mientras cada uno pone sus números', (tester) async {
      await abrirTablero(tester, ServidorFalso());

      expect(find.text('Finalizado'), findsOneWidget);
      expect(find.byKey(const Key('reglas')), findsOneWidget);
    });

    testWidgets('Siguen durante la ronda, con la tabla de la partida', (
      tester,
    ) async {
      await abrirTablero(tester, enRonda());

      expect(find.byKey(const Key('reglas')), findsOneWidget);
      expect(dados(), findsOneWidget);
    });
  });

  group('Widgets: sonidos y avisos de zonas', () {
    /// Una zona del Mapa 1 y cómo se llama en los avisos.
    final zona = mapaUno.crearTablero().regiones.firstWhere(
      (region) => region.contieneCoordenada(3, 6),
    );
    final nombre = NombresZonas(mapaUno).de(zona.id);
    final otra = mapaUno.crearTablero().regiones.firstWhere(
      (region) => region.id != zona.id,
    );

    group('Sonidos que coinciden', () {
      late List<String> bitacora;
      late SonidoLento aplausos;
      late SonidoLento tristeza;
      late SonidoLento victoria;

      setUp(() {
        bitacora = [];
        aplausos = SonidoLento('aplausos', bitacora);
        tristeza = SonidoLento('tristeza', bitacora);
        victoria = SonidoLento('victoria', bitacora);
      });

      /// Ana llena [zona] en la ronda 1; Luis ya llenó [otra] en esa ronda.
      Future<ServidorFalso> llenanLosDos(WidgetTester tester) async {
        final servidor = enRonda()
          ..proximosDados = [
            [1, 3],
          ];
        servidor
          ..ronda = 0
          ..lanzar();
        await abrirTablero(
          tester,
          servidor,
          tablero: tableroCasiLleno(),
          sonidoAplausos: aplausos,
          sonidoTristeza: tristeza,
          sonidoVictoria: victoria,
        );
        servidor.zonas = {
          '${otra.id}': {'luis': 1},
        };
        await siguienteConsulta(tester);
        await mover(tester, 1);
        return servidor;
      }

      /// Deja que la fila de sonidos pase al siguiente.
      Future<void> acaba(WidgetTester tester, SonidoLento sonido) async {
        sonido.acabar();
        await tester.pump();
      }

      testWidgets('Primero suena mi festejo y la tristeza espera', (
        tester,
      ) async {
        await llenanLosDos(tester);

        // El aviso de la zona de Luis se ve ya; su sonido espera su turno.
        expect(find.byKey(const Key('aviso-zona-ajena')), findsOneWidget);
        expect(bitacora, ['empieza aplausos']);
        expect(tristeza.sonando, isFalse);

        await acaba(tester, aplausos);

        expect(bitacora, [
          'empieza aplausos',
          'acaba aplausos',
          'empieza tristeza',
        ]);
        await acaba(tester, tristeza);
        expect(bitacora.last, 'acaba tristeza');
      });

      testWidgets('Nunca suenan dos a la vez', (tester) async {
        await llenanLosDos(tester);
        await acaba(tester, aplausos);
        await acaba(tester, tristeza);

        var sonando = 0;
        for (final paso in bitacora) {
          sonando += paso.startsWith('empieza') ? 1 : -1;
          expect(sonando, lessThanOrEqualTo(1), reason: '$bitacora');
        }
      });

      testWidgets('La victoria espera a que terminen los demás', (
        tester,
      ) async {
        final servidor = await llenanLosDos(tester);
        servidor
          ..terminada = true
          ..ganadores = ['ana'];
        await siguienteConsulta(tester);

        expect(bitacora, ['empieza aplausos']);

        await acaba(tester, aplausos);
        expect(bitacora.last, 'empieza tristeza');
        expect(victoria.sonando, isFalse);

        await acaba(tester, tristeza);
        expect(bitacora, [
          'empieza aplausos',
          'acaba aplausos',
          'empieza tristeza',
          'acaba tristeza',
          'empieza victoria',
        ]);
        await acaba(tester, victoria);
      });

      testWidgets('En silencio no suena ninguno y no se atoran', (
        tester,
      ) async {
        final control = ControlSonido.global;
        addTearDown(() => ControlSonido.global = control);
        ControlSonido.global = ControlSonido()..silenciar(true);

        await llenanLosDos(tester);

        expect(bitacora, isEmpty);
        expect(find.byKey(const Key('aviso-zona-ajena')), findsOneWidget);
      });

      testWidgets('Silenciar a la mitad corta lo que suena y lo que espera', (
        tester,
      ) async {
        final control = ControlSonido.global;
        addTearDown(() => ControlSonido.global = control);
        ControlSonido.global = ControlSonido();
        await llenanLosDos(tester);
        expect(bitacora, ['empieza aplausos']);

        await tester.tap(find.byKey(const Key('sonido-boton')));
        await tester.pump();

        expect(bitacora, ['empieza aplausos', 'corta aplausos']);
        expect(tristeza.sonando, isFalse);
      });
    });

    testWidgets('Quien llena la zona solo oye el festejo, no lo triste', (
      tester,
    ) async {
      final aplausos = SonidoFalso();
      final tristeza = SonidoFalso();
      final servidor = enRonda()
        ..proximosDados = [
          [1, 3],
        ];
      servidor
        ..ronda = 0
        ..lanzar();
      await abrirTablero(
        tester,
        servidor,
        tablero: tableroCasiLleno(),
        sonidoAplausos: aplausos,
        sonidoTristeza: tristeza,
      );

      await mover(tester, 1);
      // Su zona llega luego en el registro del servidor: tampoco suena triste.
      await siguienteConsulta(tester);

      expect(aplausos.reproducciones, 1);
      expect(tristeza.reproducciones, 0);
      expect(find.byKey(const Key('aviso-zona-ajena')), findsNothing);
    });

    testWidgets('Un movimiento que no completa zona no aplaude', (
      tester,
    ) async {
      final aplausos = SonidoFalso();
      await abrirTablero(tester, enRonda(), sonidoAplausos: aplausos);

      await mover(tester, 2);

      expect(aplausos.reproducciones, 0);
    });

    /// Ana ya jugó la ronda: lo que hicieron los demás ya se le puede avisar.
    void anaYaJugo(ServidorFalso servidor) =>
        servidor.jugaron = [...servidor.jugaron, 'ana'];

    Finder aviso() => find.byKey(const Key('aviso-zona-ajena'));

    testWidgets('Si otro llena una zona, avisa quién y cuál, y suena triste', (
      tester,
    ) async {
      final tristeza = SonidoFalso();
      final servidor = enRonda();
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      servidor.zonas = {
        '${zona.id}': {'luis': 1},
      };
      anaYaJugo(servidor);
      await siguienteConsulta(tester);

      expect(
        textoEn('aviso-zona-ajena', '@luis llenó $nombre'),
        findsOneWidget,
      );
      expect(tristeza.reproducciones, 1);
    });

    testWidgets('A media ronda, el aviso espera a que haya jugado', (
      tester,
    ) async {
      final tristeza = SonidoFalso();
      final servidor = enRonda();
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      servidor.zonas = {
        '${zona.id}': {'luis': 1},
      };
      await siguienteConsulta(tester);
      expect(aviso(), findsNothing);
      expect(tristeza.reproducciones, 0);

      await mover(tester, 2);

      expect(
        textoEn('aviso-zona-ajena', '@luis llenó $nombre'),
        findsOneWidget,
      );
      expect(tristeza.reproducciones, 1);
    });

    testWidgets('Si empata la misma zona en la misma ronda, no le llega nada', (
      tester,
    ) async {
      final aplausos = SonidoFalso();
      final tristeza = SonidoFalso();
      final servidor = enRonda()
        ..proximosDados = [
          [1, 3],
        ];
      servidor
        ..ronda = 0
        ..lanzar();
      await abrirTablero(
        tester,
        servidor,
        tablero: tableroCasiLleno(),
        sonidoAplausos: aplausos,
        sonidoTristeza: tristeza,
      );

      // Luis la llena primero en la ronda; Ana, en la misma ronda, después.
      servidor.zonas = {
        '${zona.id}': {'luis': 1},
      };
      await siguienteConsulta(tester);
      await mover(tester, 1);
      await siguienteConsulta(tester);

      expect(aplausos.reproducciones, 1);
      expect(tristeza.reproducciones, 0);
      expect(aviso(), findsNothing);
    });

    testWidgets('Si ya la había llenado antes, no le llega nada', (
      tester,
    ) async {
      final tristeza = SonidoFalso();
      final servidor = enRonda()
        ..zonas = {
          '${zona.id}': {'ana': 1},
        };
      servidor.ronda = 2;
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      servidor.zonas = {
        '${zona.id}': {'ana': 1, 'luis': 2},
      };
      anaYaJugo(servidor);
      await siguienteConsulta(tester);

      expect(aviso(), findsNothing);
      expect(tristeza.reproducciones, 0);
    });

    testWidgets('Ejemplo de 4: a quien nunca la llena le llegan los 3 avisos', (
      tester,
    ) async {
      final tristeza = SonidoFalso();
      final servidor = enRonda()..jugadores = ['luis', 'pepe', 'eva', 'ana'];
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      for (final (ronda, quien) in [(1, 'pepe'), (2, 'luis'), (3, 'eva')]) {
        servidor
          ..ronda = ronda
          ..jugaron = ['ana']
          ..zonas = {
            '${zona.id}': {...?servidor.zonas['${zona.id}'], quien: ronda},
          };
        await siguienteConsulta(tester);
        expect(
          textoEn('aviso-zona-ajena', '@$quien llenó $nombre'),
          findsOneWidget,
          reason: 'ronda $ronda',
        );
      }

      expect(tristeza.reproducciones, 3);
    });

    testWidgets('Las dos verdes son independientes: llenar una no quita el '
        'aviso de la otra', (tester) async {
      final verdes = [
        for (final region in mapaUno.crearTablero().regiones)
          if (region.tipo.tipo == TipoZona.verde) region.id,
      ];
      final tristeza = SonidoFalso();
      final servidor = enRonda()
        ..zonas = {
          '${verdes[0]}': {'ana': 1},
        };
      servidor.ronda = 2;
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      servidor.zonas = {
        '${verdes[0]}': {'ana': 1},
        '${verdes[1]}': {'luis': 2},
      };
      anaYaJugo(servidor);
      await siguienteConsulta(tester);

      expect(
        textoEn('aviso-zona-ajena', '@luis llenó la zona verde 2'),
        findsOneWidget,
      );
      expect(tristeza.reproducciones, 1);
    });

    testWidgets('Pero si otro llena la misma verde que ya tenía, nada', (
      tester,
    ) async {
      final verdes = [
        for (final region in mapaUno.crearTablero().regiones)
          if (region.tipo.tipo == TipoZona.verde) region.id,
      ];
      final tristeza = SonidoFalso();
      final servidor = enRonda()
        ..zonas = {
          '${verdes[0]}': {'ana': 1},
        };
      servidor.ronda = 2;
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      servidor.zonas = {
        '${verdes[0]}': {'ana': 1, 'luis': 2},
      };
      anaYaJugo(servidor);
      await siguienteConsulta(tester);

      expect(aviso(), findsNothing);
      expect(tristeza.reproducciones, 0);
    });

    testWidgets('Lo que ya estaba al abrir no se vuelve a avisar', (
      tester,
    ) async {
      final tristeza = SonidoFalso();
      final servidor = enRonda()
        ..zonas = {
          '${zona.id}': {'luis': 1},
        };
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      anaYaJugo(servidor);
      await siguienteConsulta(tester);

      expect(aviso(), findsNothing);
      expect(tristeza.reproducciones, 0);
    });

    testWidgets('Cada zona se avisa una sola vez', (tester) async {
      final tristeza = SonidoFalso();
      final servidor = enRonda();
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      servidor.zonas = {
        '${zona.id}': {'luis': 1},
      };
      anaYaJugo(servidor);
      await siguienteConsulta(tester);
      await siguienteConsulta(tester);
      await siguienteConsulta(tester);

      expect(tristeza.reproducciones, 1);
    });

    testWidgets('Varias a la vez: un solo aviso con todas y un solo sonido', (
      tester,
    ) async {
      final tristeza = SonidoFalso();
      final servidor = enRonda()..jugadores = ['ana', 'luis', 'eva'];
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      servidor.zonas = {
        '${zona.id}': {'luis': 1},
        '${otra.id}': {'eva': 1},
      };
      anaYaJugo(servidor);
      await siguienteConsulta(tester);

      expect(aviso(), findsOneWidget);
      expect(
        find.descendant(
          of: aviso(),
          matching: find.textContaining('@luis llenó'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: aviso(),
          matching: find.textContaining('@eva llenó'),
        ),
        findsOneWidget,
      );
      expect(tristeza.reproducciones, 1);
    });

    testWidgets('Las zonas propias no se avisan como ajenas', (tester) async {
      final tristeza = SonidoFalso();
      final servidor = enRonda();
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      servidor.zonas = {
        '${zona.id}': {'ana': 1},
      };
      anaYaJugo(servidor);
      await siguienteConsulta(tester);

      expect(aviso(), findsNothing);
      expect(tristeza.reproducciones, 0);
    });

    testWidgets('Con la partida terminada ya no hay avisos', (tester) async {
      final tristeza = SonidoFalso();
      final servidor = enRonda();
      await abrirTablero(tester, servidor, sonidoTristeza: tristeza);

      servidor
        ..zonas = {
          '${zona.id}': {'luis': 1},
        }
        ..terminada = true
        ..ganadores = ['luis'];
      anaYaJugo(servidor);
      await siguienteConsulta(tester);

      expect(aviso(), findsNothing);
      expect(tristeza.reproducciones, 0);
    });
  });

  group('Widgets: zonas completadas en la partida', () {
    final zona = mapaUno.crearTablero().regiones.firstWhere(
      (region) => region.contieneCoordenada(3, 6),
    );
    final nombre = NombresZonas(mapaUno).de(zona.id);

    testWidgets('En multijugador se ve el apartado de zonas completadas', (
      tester,
    ) async {
      await abrirTablero(tester, enRonda());

      expect(find.byKey(const Key('registro-zonas')), findsOneWidget);
      expect(find.byKey(const Key('registro-zonas-vacio')), findsOneWidget);
    });

    testWidgets('Cuando otro llena una zona, queda anotada con su lugar', (
      tester,
    ) async {
      final servidor = enRonda();
      await abrirTablero(tester, servidor);

      servidor.zonas = {
        '${zona.id}': {'luis': 1},
      };
      await siguienteConsulta(tester);

      expect(textoEn('registro-zonas', '@luis llenó $nombre'), findsOneWidget);
      expect(find.byKey(Key('registro-lugar-${zona.id}-luis')), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(Key('registro-lugar-${zona.id}-luis')))
            .data,
        startsWith('1.º'),
      );
    });

    testWidgets('La zona propia se anota en cuanto se llena', (tester) async {
      final servidor = enRonda()
        ..proximosDados = [
          [1, 3],
        ];
      servidor
        ..ronda = 0
        ..lanzar()
        ..fallaTurno = true;
      await abrirTablero(tester, servidor, tablero: tableroCasiLleno());

      await mover(tester, 1);

      expect(
        textoEn('registro-zonas', '@ana (tú) llenó $nombre'),
        findsOneWidget,
      );
    });

    testWidgets('En el celular va bajo el historial, junto a los puntos', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final servidor = enRonda()
        ..zonas = {
          '${zona.id}': {'luis': 1},
        };
      servidor.ronda = 2;

      await abrirTablero(tester, servidor);

      final registro = tester.getRect(find.byKey(const Key('registro-zonas')));
      final historial = tester.getRect(find.byKey(const Key('dice-history')));
      final puntos = tester.getRect(find.byType(TablaPuntosPartida));
      expect(registro.left, historial.left);
      expect(registro.top, greaterThan(historial.bottom));
      expect(registro.right, lessThan(puntos.left));
      expect(registro.top, lessThan(puntos.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('En una partida individual no aparece', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: TableroPage(
            sonidoDados: SonidoFalso(),
            sonidoVictoria: SonidoFalso(),
            sonidoMonedas: SonidoFalso(),
          ),
        ),
      );

      expect(find.byKey(const Key('registro-zonas')), findsNothing);
    });
  });

  group('Widgets: los tableros de los demás mientras se juega', () {
    /// El tablero de luis con un 5 en la primera celda y lo demás vacío.
    final deLuis = '5${'0' * 48}';

    Finder enTira(Finder buscado) => find.descendant(
      of: find.byKey(const Key('tableros-rivales')),
      matching: buscado,
    );

    testWidgets('Arriba del tablero se ve el de cada uno de los demás', (
      tester,
    ) async {
      final servidor = enRonda()..tablerosEnJuego = {'luis': deLuis};
      await abrirTablero(tester, servidor);

      expect(find.byKey(const Key('tableros-rivales')), findsOneWidget);
      expect(enTira(find.byKey(const Key('rival-luis'))), findsOneWidget);
      expect(enTira(find.text('@luis')), findsOneWidget);
      expect(enTira(find.text('5')), findsOneWidget);
      // Va arriba del tablero propio, no lo tapa.
      final tira = tester.getRect(find.byKey(const Key('tableros-rivales')));
      final (fila, columna) = mapaUno.celdasIniciales.first;
      final celda = tester.getRect(
        find.byKey(Key('initial-cell-$fila-$columna')),
      );
      expect(tira.bottom, lessThanOrEqualTo(celda.top));
    });

    testWidgets('El propio no sale en la tira', (tester) async {
      final servidor = enRonda()..tablerosEnJuego = {'luis': deLuis};
      await abrirTablero(tester, servidor);

      expect(enTira(find.byKey(const Key('rival-ana'))), findsNothing);
    });

    testWidgets('Dice los puntos de cada uno', (tester) async {
      final servidor = enRonda()
        ..tablerosEnJuego = {'luis': deLuis}
        ..zonas = {
          '1': {'luis': 1},
        };
      await abrirTablero(tester, servidor);

      final puntos = tester
          .widget<Text>(find.byKey(const Key('rival-puntos-luis')))
          .data!;
      expect(puntos, endsWith(' pts'));
      expect(puntos, isNot('0 pts'));
    });

    testWidgets('Al tocarlo se ve en grande, y se puede cerrar', (
      tester,
    ) async {
      final servidor = enRonda()..tablerosEnJuego = {'luis': deLuis};
      await abrirTablero(tester, servidor);

      await tester.tap(find.byKey(const Key('rival-luis')));
      await tester.pumpAndSettle();

      final ventana = find.byKey(const Key('rival-ampliado'));
      expect(ventana, findsOneWidget);
      expect(
        find.descendant(of: ventana, matching: find.text('@luis')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: ventana, matching: find.text('5')),
        findsOneWidget,
      );
      // En la ronda 1 se ve cómo empezó.
      expect(find.text('Así empezó su tablero'), findsOneWidget);
      // Es mucho más grande que la miniatura.
      final grande = tester.getSize(
        find.descendant(of: ventana, matching: find.byType(TableroMini)),
      );
      expect(grande.width, greaterThan(TablerosRivales.ladoMini * 2.5));

      await tester.tap(find.byKey(const Key('rival-ampliado-cerrar')));
      await tester.pumpAndSettle();
      expect(ventana, findsNothing);
    });

    testWidgets('Se actualiza al llegar la siguiente ronda', (tester) async {
      final servidor = enRonda()..tablerosEnJuego = {'luis': deLuis};
      await abrirTablero(tester, servidor);
      expect(enTira(find.text('4')), findsNothing);

      // Se cerró la ronda: luis puso un 4 y el servidor manda la foto nueva.
      servidor
        ..tablerosEnJuego = {'luis': '54${'0' * 47}'}
        ..lanzar();
      await siguienteConsulta(tester);

      expect(enTira(find.text('5')), findsOneWidget);
      expect(enTira(find.text('4')), findsOneWidget);
      await tester.tap(find.byKey(const Key('rival-luis')));
      await tester.pumpAndSettle();
      expect(find.text('Así iba al terminar la ronda 1'), findsOneWidget);
    });

    testWidgets('Quien abandonó se marca, pero su tablero sigue', (
      tester,
    ) async {
      final servidor = enRonda()
        ..jugadores = ['ana', 'luis']
        ..tablerosEnJuego = {'luis': deLuis, 'eva': '3${'0' * 48}'};
      await abrirTablero(tester, servidor);

      expect(enTira(find.byKey(const Key('rival-eva'))), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('rival-puntos-eva'))).data,
        'Abandonó',
      );
    });

    testWidgets('Mientras se ponen los números iniciales no hay tira', (
      tester,
    ) async {
      await abrirTablero(tester, ServidorFalso());

      expect(find.byKey(const Key('tableros-rivales')), findsNothing);
    });

    testWidgets('Un servidor que no los manda no rompe nada', (tester) async {
      await abrirTablero(tester, enRonda());

      expect(find.byKey(const Key('tableros-rivales')), findsNothing);
      expect(dados(), findsOneWidget);
    });
  });
}
