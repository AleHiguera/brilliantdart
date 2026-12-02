// Prueba unitaria: el tema del Reino de Slime (Mapa 4), el slime que se
// estira y gotea, y el charco con gotas de los números iniciales.

import 'dart:math' as math;

import 'package:brilliant_mobile/copo_progreso.dart';
import 'package:brilliant_mobile/goteo_slime.dart';
import 'package:brilliant_mobile/gota_progreso.dart';
import 'package:brilliant_mobile/tema_mapa.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

/// Verde: más verde que azul.
bool verdoso(Color color) => color.g > color.b;

void andar(GoteoSlime goteo, double segundos) {
  for (var t = 0.0; t < segundos - 1e-9; t += 0.1) {
    goteo.avanzar(0.1);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Unitarias: Reino de Slime, nombre y temática', () {
    test('El Mapa 4 se llama Reino de Slime', () {
      expect(TemaMapa.de(4), same(TemaMapa.reinoSlime));
      expect(TemaMapa.reinoSlime.nombre, 'Reino de Slime');
      expect(TemaMapa.reinoSlime.numero, 4);
      expect(TemaMapa.reinoSlime.tieneNombrePropio, isTrue);
    });

    test('Los cuatro mapas ya tienen su reino, cada uno distinto', () {
      final nombres = {for (var n = 1; n <= 4; n++) TemaMapa.de(n).nombre};
      expect(nombres, {
        'Reino Helado',
        'Reino del Fuego',
        'Reino Dulce',
        'Reino de Slime',
      });
      final fondos = {for (var n = 1; n <= 4; n++) TemaMapa.de(n).imagenFondo};
      expect(fondos.length, 4);
    });

    test('Tiene su propio fondo, que viene dentro de la app', () async {
      final imagen = TemaMapa.reinoSlime.imagenFondo!;
      final datos = await rootBundle.load(imagen);

      expect(imagen, 'assets/imagenes/fondo_reino_slime.jpg');
      expect(datos.lengthInBytes, inExclusiveRange(0, 1024 * 1024));
    });

    test('El fondo ya no trae el logo del canal (se recortó)', () async {
      final bytes = (await rootBundle.load(
        TemaMapa.reinoSlime.imagenFondo!,
      )).buffer.asUint8List();
      final imagen = await decodeImageFromList(bytes);

      // La original medía 1280 de ancho con el logo a la derecha.
      expect(imagen.width, lessThan(1060));
      expect(imagen.height, 720);
    });

    test('Gotea slime y usa el charco con gotas; nada de lo demás', () {
      final tema = TemaMapa.reinoSlime;
      expect(tema.particulas, ParticulasMapa.slime);
      expect(tema.slime, isTrue);
      expect(tema.indicador, IndicadorIniciales.gota);
      expect(tema.gota, isTrue);
      expect(tema.nieve || tema.brasas || tema.dulces, isFalse);
      expect(tema.copoDeNieve || tema.llama || tema.menta, isFalse);
    });

    test('Los otros reinos no usan slime ni gotas', () {
      for (final n in [1, 2, 3]) {
        expect(TemaMapa.de(n).slime, isFalse);
        expect(TemaMapa.de(n).gota, isFalse);
      }
    });

    test('Su icono en el menú es una gotita verde', () {
      expect(TemaMapa.reinoSlime.icono, Icons.water_drop);
      expect(TemaMapa.reinoSlime.colorIcono, ColoresSlime.verde);
    });

    test('Sus bordes, barra, tarjeta del menú y flecha son verdes', () {
      final tema = TemaMapa.reinoSlime;
      for (final color in [
        tema.bordeTarjeta,
        tema.sombraTarjeta,
        tema.lineaBarra,
        ...tema.barra.colors,
        ...tema.tarjetaDestacada.colors,
        ...tema.botonRedondo.colors,
      ]) {
        expect(verdoso(color), isTrue, reason: '$color');
      }
    });

    test('Las tarjetas son claras y casi opacas para leerse en la cueva', () {
      final tarjeta = TemaMapa.reinoSlime.tarjeta;
      expect(tarjeta.computeLuminance(), greaterThan(0.85));
      expect(tarjeta.a, greaterThan(0.9));
    });

    test('El título negro se lee bien en su barra', () {
      for (final color in TemaMapa.reinoSlime.barra.colors) {
        final contraste =
            (color.withValues(alpha: 1).computeLuminance() + 0.05) / 0.05;
        expect(contraste, greaterThan(10));
      }
    });

    test('El velo es ligero: la cueva se ve bien', () {
      for (final color in TemaMapa.reinoSlime.veloFondo!.colors) {
        expect(color.a, lessThan(0.2));
      }
    });
  });

  group('Unitarias: slime que se estira y gotea', () {
    test('Hay tantos hilos como se piden, repartidos a lo ancho', () {
      final goteo = GoteoSlime(cantidad: 9);
      expect(goteo.hilos.length, 9);
      final xs = goteo.hilos.map((h) => h.x).toList();
      for (var i = 1; i < xs.length; i++) {
        expect(xs[i], greaterThan(xs[i - 1]));
      }
      expect(xs.first, greaterThan(0));
      expect(xs.last, lessThan(1));
      expect(GoteoSlime().hilos.length, 9);
    });

    test('Cada hilo tiene su largo, velocidad y grosor en su rango', () {
      for (final hilo in GoteoSlime(cantidad: 50).hilos) {
        expect(
          hilo.largoMaximo,
          inInclusiveRange(GoteoSlime.largoMinimo, GoteoSlime.largoMaximo),
        );
        expect(
          hilo.velocidad,
          inInclusiveRange(
            GoteoSlime.velocidadMinima,
            GoteoSlime.velocidadMaxima,
          ),
        );
        expect(
          hilo.grosor,
          inInclusiveRange(GoteoSlime.grosorMinimo, GoteoSlime.grosorMaximo),
        );
        expect(hilo.largo, lessThan(hilo.largoMaximo));
        expect(hilo.gota, isNull);
      }
    });

    test('Se estira despacito con el tiempo', () {
      final goteo = GoteoSlime(cantidad: 1);
      final hilo = goteo.hilos.single..largo = 0;
      goteo.avanzar(0.1);

      expect(hilo.largo, closeTo(hilo.velocidad * 0.1, 1e-9));
      expect(hilo.gota, isNull);
    });

    test('Mientras se estira, la gota de la punta engorda', () {
      final hilo = HiloSlime(
        x: 0.5,
        largoMaximo: 0.2,
        velocidad: 0.02,
        grosor: 4,
      );
      expect(hilo.estirado, 0);
      hilo.largo = 0.1;
      expect(hilo.estirado, 0.5);
      hilo.largo = 0.3;
      expect(hilo.estirado, 1);
    });

    test(
      'Al llegar a su largo, la gota se suelta y el hilo vuelve a empezar',
      () {
        final goteo = GoteoSlime(cantidad: 1);
        final hilo = goteo.hilos.single;
        final largo = hilo.largoMaximo;
        hilo.largo = largo - 0.0001;
        goteo.avanzar(0.1);

        expect(hilo.gota, isNotNull);
        expect(hilo.gota!.y, closeTo(largo, 1e-9));
        expect(hilo.largo, 0);
        expect(
          hilo.largoMaximo,
          inInclusiveRange(GoteoSlime.largoMinimo, GoteoSlime.largoMaximo),
        );
      },
    );

    test('La gota que se soltó cae cada vez más rápido', () {
      final goteo = GoteoSlime(cantidad: 1);
      final hilo = goteo.hilos.single..gota = GotaCayendo(y: 0.2);
      final gota = hilo.gota!;
      goteo.avanzar(0.1);
      final primera = gota.y - 0.2;
      final antes = gota.y;
      goteo.avanzar(0.1);

      expect(gota.y - antes, greaterThan(primera));
      expect(gota.velocidad, closeTo(GoteoSlime.gravedad * 0.2, 1e-9));
    });

    test('Al salir por abajo la gota desaparece', () {
      final goteo = GoteoSlime(cantidad: 1);
      final hilo = goteo.hilos.single..gota = GotaCayendo(y: 1.04);
      hilo.gota!.velocidad = 1;
      goteo.avanzar(0.1);

      expect(hilo.gota, isNull);
    });

    test('Gotea una y otra vez sin parar', () {
      final goteo = GoteoSlime(cantidad: 3);
      var sueltas = 0;
      final antes = goteo.hilos.map((h) => h.gota).toList();
      for (var i = 0; i < 600; i++) {
        goteo.avanzar(0.1);
        for (var j = 0; j < 3; j++) {
          final gota = goteo.hilos[j].gota;
          if (gota != null && !identical(gota, antes[j])) sueltas++;
          antes[j] = gota;
        }
      }

      // En un minuto cada hilo suelta varias gotas.
      expect(sueltas, greaterThanOrEqualTo(6));
    });

    test('Nunca se estira de más ni se pierde en un minuto', () {
      final goteo = GoteoSlime(cantidad: 9);
      for (var i = 0; i < 600; i++) {
        goteo.avanzar(0.1);
        for (final hilo in goteo.hilos) {
          expect(hilo.largo, lessThanOrEqualTo(GoteoSlime.largoMaximo));
          if (hilo.gota case final gota?) {
            expect(gota.y, lessThanOrEqualTo(GoteoSlime.abajo + 0.2));
          }
        }
      }
    });

    test('Un tiempo de 0 o negativo no lo mueve', () {
      final goteo = GoteoSlime(cantidad: 3);
      final antes = goteo.hilos.map((h) => h.largo).toList();
      goteo
        ..avanzar(0)
        ..avanzar(-1);

      expect(goteo.hilos.map((h) => h.largo).toList(), antes);
    });

    test('Un salto grande de tiempo no lo hace gotear de golpe', () {
      final goteo = GoteoSlime(cantidad: 1);
      final hilo = goteo.hilos.single..largo = 0;
      goteo.avanzar(30);

      expect(hilo.largo, closeTo(hilo.velocidad * 0.1, 1e-9));
      expect(hilo.gota, isNull);
    });

    test('Con la misma semilla sale igual', () {
      List<(double, double)> datos(GoteoSlime g) =>
          g.hilos.map((h) => (h.x, h.largoMaximo)).toList();
      expect(datos(GoteoSlime(semilla: 3)), datos(GoteoSlime(semilla: 3)));
    });

    test('Andar un rato no rompe nada', () {
      final goteo = GoteoSlime();
      andar(goteo, 120);
      expect(goteo.hilos.length, 9);
    });

    test('Ninguna gota desaparece en el aire: cae antes de soltar otra', () {
      // Lo más rápido que un hilo vuelve a soltar gota (el largo más corto a
      // la velocidad más alta) contra lo más que tarda en caer una gota (desde
      // el largo más corto hasta salir por abajo, partiendo quieta).
      const recarga = GoteoSlime.largoMinimo / GoteoSlime.velocidadMaxima;
      final caida = math.sqrt(
        2 * (GoteoSlime.abajo - GoteoSlime.largoMinimo) / GoteoSlime.gravedad,
      );
      expect(caida, lessThan(recarga));

      // Y lo mismo andando de verdad, cuadro a cuadro y a saltos grandes.
      for (final paso in [1 / 60, 0.1, 0.5]) {
        for (var semilla = 0; semilla < 20; semilla++) {
          final goteo = GoteoSlime(cantidad: 12, semilla: semilla);
          for (var cuadro = 0; cuadro < 60 / paso; cuadro++) {
            final antes = [for (final h in goteo.hilos) h.gota];
            goteo.avanzar(paso);
            for (var i = 0; i < goteo.hilos.length; i++) {
              final vieja = antes[i];
              if (vieja != null && !identical(goteo.hilos[i].gota, vieja)) {
                expect(
                  vieja.y,
                  greaterThan(GoteoSlime.abajo),
                  reason: 'semilla $semilla, paso $paso, hilo $i',
                );
              }
            }
          }
        }
      }
    });
  });

  group('Unitarias: el charco de slime de los números iniciales', () {
    test('Tiene 6 gotas, de izquierda a derecha, dentro del dibujo', () {
      final posiciones = PintorGotaProgreso.posiciones;
      expect(posiciones.length, 6);
      expect(PintorGotaProgreso.largos.length, 6);
      for (var i = 1; i < 6; i++) {
        expect(posiciones[i], greaterThan(posiciones[i - 1]));
      }
      expect(posiciones.first, greaterThan(0));
      expect(posiciones.last, lessThan(1));
    });

    test('Las gotas tienen distintos largos, como slime de verdad', () {
      expect(PintorGotaProgreso.largos.toSet().length, greaterThan(3));
      for (final largo in PintorGotaProgreso.largos) {
        expect(largo, inInclusiveRange(0.5, 1));
      }
    });

    test('Se llena igual que el copo, la llama y la menta', () {
      expect(llenadoBrazos(2), [1, 1, 0, 0, 0, 0]);
    });

    test('Cada gota cuelga del charco y cabe en el dibujo', () {
      const tamano = Size.square(64);
      for (var i = 0; i < 6; i++) {
        final x = tamano.width * PintorGotaProgreso.posiciones[i];
        final largo =
            tamano.height *
            (0.97 - PintorGotaProgreso.bordeCharco) *
            PintorGotaProgreso.largos[i];
        final caja = PintorGotaProgreso.gota(tamano, x, largo).getBounds();
        expect(
          caja.top,
          lessThanOrEqualTo(tamano.height * PintorGotaProgreso.bordeCharco),
        );
        expect(caja.bottom, lessThanOrEqualTo(tamano.height + 0.5));
        expect(caja.left, greaterThanOrEqualTo(0));
        expect(caja.right, lessThanOrEqualTo(tamano.width));
      }
    });

    test('El charco va arriba, a lo ancho', () {
      const tamano = Size.square(64);
      final caja = PintorGotaProgreso.charcoDeArriba(tamano).getBounds();

      expect(caja.top, lessThan(4));
      expect(caja.width, greaterThan(tamano.width * 0.85));
      expect(
        caja.bottom,
        lessThan(tamano.height * PintorGotaProgreso.bordeCharco + 5),
      );
    });

    test('Solo se vuelve a pintar si cambió el avance', () {
      expect(
        PintorGotaProgreso(3).shouldRepaint(PintorGotaProgreso(3)),
        isFalse,
      );
      expect(
        PintorGotaProgreso(3).shouldRepaint(PintorGotaProgreso(4)),
        isTrue,
      );
    });

    test('Lo que falta por llenar es limón muy claro', () {
      expect(ColoresSlime.vacio.computeLuminance(), greaterThan(0.8));
      expect(verdoso(ColoresSlime.vacio), isTrue);
    });
  });
}
