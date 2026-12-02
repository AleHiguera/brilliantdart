// Prueba unitaria: el tema del Reino Dulce (Mapa 3), los dulcecitos que caen
// y el dulce de menta de los números iniciales.

import 'dart:math' as math;

import 'package:brilliant_mobile/copo_progreso.dart';
import 'package:brilliant_mobile/dulces.dart';
import 'package:brilliant_mobile/menta_progreso.dart';
import 'package:brilliant_mobile/tema_mapa.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

/// Un color pastel es claro: mucho de cada canal.
bool pastel(Color color) => color.computeLuminance() > 0.35;

void andar(Dulces dulces, double segundos) {
  for (var t = 0.0; t < segundos - 1e-9; t += 0.1) {
    dulces.avanzar(0.1);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Unitarias: Reino Dulce, nombre y temática', () {
    test('El Mapa 3 se llama Reino Dulce', () {
      expect(TemaMapa.de(3), same(TemaMapa.reinoDulce));
      expect(TemaMapa.reinoDulce.nombre, 'Reino Dulce');
      expect(TemaMapa.reinoDulce.numero, 3);
      expect(TemaMapa.reinoDulce.tieneNombrePropio, isTrue);
    });

    test('Tiene su propio fondo, que viene dentro de la app', () async {
      final imagen = TemaMapa.reinoDulce.imagenFondo!;
      final datos = await rootBundle.load(imagen);

      expect(imagen, 'assets/imagenes/fondo_reino_dulce.jpg');
      expect(datos.lengthInBytes, inExclusiveRange(0, 1024 * 1024));
    });

    test(
      'Caen dulces y usa la menta; nada de nieve, brasas, copo ni llama',
      () {
        final tema = TemaMapa.reinoDulce;
        expect(tema.particulas, ParticulasMapa.dulces);
        expect(tema.dulces, isTrue);
        expect(tema.indicador, IndicadorIniciales.menta);
        expect(tema.menta, isTrue);
        expect(tema.nieve || tema.brasas, isFalse);
        expect(tema.copoDeNieve || tema.llama, isFalse);
      },
    );

    test('Los otros reinos no usan dulces ni menta', () {
      for (final tema in [TemaMapa.reinoHelado, TemaMapa.reinoDelFuego]) {
        expect(tema.dulces, isFalse);
        expect(tema.menta, isFalse);
      }
    });

    test('Un mapa sin reino sigue sin temática', () {
      final tema = TemaMapa.de(5);
      expect(tema.nombre, 'Mapa 5');
      expect(tema.imagenFondo, isNull);
      expect(tema.particulas, ParticulasMapa.ninguna);
      expect(tema.indicador, IndicadorIniciales.rueda);
    });

    test('Su icono en el menú es un helado rosa', () {
      expect(TemaMapa.reinoDulce.icono, Icons.icecream);
      expect(TemaMapa.reinoDulce.colorIcono, ColoresDulce.rosa);
    });

    test('Sus tarjetas son blanco rosado, claras y casi opacas', () {
      final tarjeta = TemaMapa.reinoDulce.tarjeta;
      expect(tarjeta.computeLuminance(), greaterThan(0.85));
      expect(tarjeta.a, greaterThan(0.9));
      expect(tarjeta.r, greaterThan(tarjeta.g));
    });

    test('Sus bordes, barra y tarjeta del menú son rosas o lilas pastel', () {
      final tema = TemaMapa.reinoDulce;
      for (final color in [
        tema.bordeTarjeta,
        ...tema.barra.colors,
        ...tema.tarjetaDestacada.colors,
      ]) {
        expect(pastel(color), isTrue, reason: '$color');
        expect(color.r, greaterThanOrEqualTo(color.g), reason: '$color');
      }
    });

    test('Su flecha es rosa chicle', () {
      for (final color in TemaMapa.reinoDulce.botonRedondo.colors) {
        expect(color.r, greaterThan(color.g));
        expect(color.b, greaterThan(color.g));
      }
    });

    test('El título negro se lee bien en su barra', () {
      for (final color in TemaMapa.reinoDulce.barra.colors) {
        final contraste =
            (color.withValues(alpha: 1).computeLuminance() + 0.05) / 0.05;
        expect(contraste, greaterThan(10));
      }
    });

    test('El velo es ligero: el castillo se ve bien', () {
      for (final color in TemaMapa.reinoDulce.veloFondo!.colors) {
        expect(color.a, lessThan(0.25));
      }
    });

    test('Mientras carga se ve el celeste de su cielo', () {
      final cielo = TemaMapa.reinoDulce.colorCielo;
      expect(cielo.b, greaterThan(cielo.r));
    });
  });

  group('Unitarias: dulcecitos que caen', () {
    test('Hay tantos como se piden, dentro de sus rangos', () {
      final dulces = Dulces(cantidad: 100);
      expect(dulces.dulces.length, 100);
      for (final dulce in dulces.dulces) {
        expect(dulce.x, inInclusiveRange(0, 1));
        expect(dulce.y, inInclusiveRange(0, 1));
        expect(
          dulce.tamano,
          inInclusiveRange(Dulces.tamanoMinimo, Dulces.tamanoMaximo),
        );
        expect(
          dulce.velocidad,
          inInclusiveRange(Dulces.velocidadMinima, Dulces.velocidadMaxima),
        );
        expect(dulce.color, inInclusiveRange(0, Dulces.colores.length - 1));
      }
      expect(Dulces().dulces.length, 18);
    });

    test('Al empezar se ven los tres tipos y varios colores', () {
      final dulces = Dulces(cantidad: 6);
      expect(
        dulces.dulces.map((d) => d.tipo).toSet(),
        TipoDulce.values.toSet(),
      );
      expect(dulces.dulces.map((d) => d.color).toSet().length, greaterThan(3));
    });

    test('Caen con el tiempo', () {
      final dulces = Dulces(cantidad: 1)..dulces.single.y = 0.3;
      final dulce = dulces.dulces.single;
      dulces.avanzar(0.1);

      expect(dulce.y, closeTo(0.3 + dulce.velocidad * 0.1, 1e-9));
    });

    test('Giran mientras caen', () {
      final dulces = Dulces(cantidad: 6);
      final antes = dulces.dulces.map((d) => d.giro).toList();
      andar(dulces, 1);

      for (var i = 0; i < 6; i++) {
        final dulce = dulces.dulces[i];
        expect(dulce.giro, closeTo(antes[i] + dulce.velocidadGiro * 1, 1e-6));
      }
      expect(dulces.dulces.any((d) => d.velocidadGiro != 0), isTrue);
    });

    test('Caen despacito: más lento que la nieve', () {
      expect(Dulces.velocidadMaxima, lessThanOrEqualTo(0.06));
    });

    test('Al salir por abajo vuelven a caer desde arriba', () {
      final dulces = Dulces(cantidad: 1);
      final dulce = dulces.dulces.single..y = 1.049;
      andar(dulces, 1);

      expect(dulce.y, lessThan(0.1));
      expect(dulce.x, inInclusiveRange(0, 1));
    });

    test('Al volver a caer cambian de tipo o color a veces', () {
      final dulces = Dulces(cantidad: 10);
      final tipos = <(TipoDulce, int)>{};
      for (var i = 0; i < 3000; i++) {
        dulces.avanzar(0.1);
        for (final dulce in dulces.dulces) {
          tipos.add((dulce.tipo, dulce.color));
        }
      }

      expect(tipos.length, greaterThan(10));
    });

    test('Nunca se pierden: en un minuto siguen todos en su rango', () {
      final dulces = Dulces(cantidad: 30);
      for (var i = 0; i < 600; i++) {
        dulces.avanzar(0.1);
        for (final dulce in dulces.dulces) {
          expect(dulce.y, inInclusiveRange(Dulces.arriba, Dulces.abajo));
        }
      }
      expect(dulces.dulces.length, 30);
    });

    test('Un tiempo de 0 o negativo no los mueve', () {
      final dulces = Dulces(cantidad: 4);
      final antes = dulces.dulces.map((d) => (d.y, d.giro)).toList();
      dulces
        ..avanzar(0)
        ..avanzar(-3);

      expect(dulces.dulces.map((d) => (d.y, d.giro)).toList(), antes);
    });

    test('Un salto grande de tiempo no los hace caer de golpe', () {
      final dulces = Dulces(cantidad: 1)..dulces.single.y = 0.5;
      dulces.avanzar(15);

      expect(
        dulces.dulces.single.y,
        closeTo(0.5 + dulces.dulces.single.velocidad * 0.1, 1e-9),
      );
    });

    test('Con la misma semilla salen igual', () {
      List<(double, double, TipoDulce)> datos(Dulces d) =>
          d.dulces.map((x) => (x.x, x.y, x.tipo)).toList();
      expect(datos(Dulces(semilla: 4)), datos(Dulces(semilla: 4)));
    });

    test('Sus colores son pastel y distintos', () {
      expect(Dulces.colores.toSet().length, Dulces.colores.length);
      for (final valor in Dulces.colores) {
        expect(pastel(Color(valor)), isTrue, reason: valor.toRadixString(16));
      }
    });
  });

  group('Unitarias: el dulce de menta de los números iniciales', () {
    test('La primera franja empieza arriba y se reparten cada sexto', () {
      expect(PintorMentaProgreso.anguloFranja(0), closeTo(-math.pi / 2, 1e-9));
      for (var i = 1; i < 6; i++) {
        expect(
          PintorMentaProgreso.anguloFranja(i) -
              PintorMentaProgreso.anguloFranja(i - 1),
          closeTo(math.pi / 3, 1e-9),
        );
      }
    });

    test('Cada franja ocupa medio sexto: la otra mitad queda blanca', () {
      expect(PintorMentaProgreso.anchoFranja, closeTo(math.pi / 6, 1e-9));
    });

    test('Se pinta igual que el copo y la llama', () {
      expect(llenadoBrazos(3), [1, 1, 1, 0, 0, 0]);
      expect(llenadoBrazos(6), [1, 1, 1, 1, 1, 1]);
    });

    test('Una franja llena llega al borde y no se sale del dulce', () {
      const centro = Offset(32, 32);
      const radio = 22.0;
      for (var i = 0; i < 6; i++) {
        final caja = PintorMentaProgreso.franja(
          centro,
          radio,
          i,
          1,
        ).getBounds();
        expect(caja.left, greaterThanOrEqualTo(centro.dx - radio - 0.01));
        expect(caja.right, lessThanOrEqualTo(centro.dx + radio + 0.01));
        expect(caja.top, greaterThanOrEqualTo(centro.dy - radio - 0.01));
        expect(caja.bottom, lessThanOrEqualTo(centro.dy + radio + 0.01));
      }
    });

    test('A medio pintar, la franja es más corta', () {
      const centro = Offset(32, 32);
      final llena = PintorMentaProgreso.franja(centro, 22, 0, 1).getBounds();
      final media = PintorMentaProgreso.franja(centro, 22, 0, 0.5).getBounds();

      expect(media.height * media.width, lessThan(llena.height * llena.width));
    });

    test('Las franjas empiezan después del centro blanco', () {
      const centro = Offset(32, 32);
      const radio = 22.0;
      final franja = PintorMentaProgreso.franja(centro, radio, 0, 1);

      expect(franja.contains(centro), isFalse);
    });

    test('Una fracción fuera de rango se toma como vacía o llena', () {
      const centro = Offset(32, 32);
      final llena = PintorMentaProgreso.franja(centro, 22, 2, 1).getBounds();
      final demasiado = PintorMentaProgreso.franja(
        centro,
        22,
        2,
        3,
      ).getBounds();

      expect(demasiado, llena);
    });

    test('Va en espiral: el borde de la franja está girado', () {
      const centro = Offset(32, 32);
      const radio = 22.0;
      final franja = PintorMentaProgreso.franja(centro, radio, 0, 1);
      // Recta hacia arriba quedaría en x = 32; en espiral se va a la derecha.
      expect(franja.getBounds().right, greaterThan(centro.dx + 5));
    });

    test('Solo se vuelve a pintar si cambió el avance', () {
      expect(
        PintorMentaProgreso(1).shouldRepaint(PintorMentaProgreso(1)),
        isFalse,
      );
      expect(
        PintorMentaProgreso(1).shouldRepaint(PintorMentaProgreso(2)),
        isTrue,
      );
    });

    test('Lo que falta por pintar es rosita muy claro', () {
      expect(ColoresDulce.vacio.computeLuminance(), greaterThan(0.75));
      expect(ColoresDulce.vacio.r, greaterThan(ColoresDulce.vacio.g));
    });
  });
}
