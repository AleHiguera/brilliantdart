// Prueba unitaria: los grises de las letras secundarias se leen bien (buen
// contraste sobre las tarjetas de todos los mapas) y ya no quedan letras en
// negro transparente que se veían apenas.

import 'dart:io';
import 'dart:math' as math;

import 'package:brilliant_mobile/colores_texto.dart';
import 'package:brilliant_mobile/tema_mapa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Contraste entre dos colores opacos, como lo mide la guía WCAG (de 1 a 21).
double contraste(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Un color con transparencia puesto encima de [fondo].
Color sobre(Color color, Color fondo) => Color.alphaBlend(color, fondo);

void main() {
  group('Unitarias: grises de las letras', () {
    // Los fondos donde van las letras: blanco y las tarjetas de cada mapa
    // (que son casi opacas, encima de un fondo blanco).
    final fondos = <String, Color>{
      'blanco': Colors.white,
      for (final n in [1, 2, 3, 4])
        TemaMapa.de(n).nombre: sobre(TemaMapa.de(n).tarjeta, Colors.white),
    };

    test('Son grises sólidos, sin transparencia', () {
      for (final color in [
        ColoresTexto.secundario,
        ColoresTexto.tenue,
        ColoresTexto.salonFama,
      ]) {
        expect(color.a, 1.0);
      }
    });

    test('El secundario se lee muy bien en todos los fondos', () {
      for (final MapEntry(key: nombre, value: fondo) in fondos.entries) {
        expect(
          contraste(ColoresTexto.secundario, fondo),
          greaterThanOrEqualTo(7),
          reason: nombre,
        );
      }
    });

    test('El tenue y el del Salón de la Fama también se leen bien', () {
      for (final MapEntry(key: nombre, value: fondo) in fondos.entries) {
        expect(
          contraste(ColoresTexto.tenue, fondo),
          greaterThanOrEqualTo(4.5),
          reason: nombre,
        );
        expect(
          contraste(ColoresTexto.salonFama, fondo),
          greaterThanOrEqualTo(4.5),
          reason: nombre,
        );
      }
    });

    test('Son más oscuros que los negros transparentes de antes', () {
      const blanco = Colors.white;
      expect(
        contraste(ColoresTexto.secundario, blanco),
        greaterThan(contraste(sobre(Colors.black54, blanco), blanco)),
      );
      expect(
        contraste(ColoresTexto.tenue, blanco),
        greaterThan(contraste(sobre(Colors.black45, blanco), blanco)),
      );
      expect(
        contraste(ColoresTexto.salonFama, blanco),
        greaterThan(contraste(const Color(0xFF8A8577), blanco)),
      );
    });

    test('El tenue se distingue del secundario (sigue viéndose apagado)', () {
      expect(
        ColoresTexto.tenue.computeLuminance(),
        greaterThan(ColoresTexto.secundario.computeLuminance()),
      );
    });

    test('Ya no quedan letras en negro transparente claro', () {
      final claro = RegExp(r'Colors\.black(54|45|38)\b|0xFF8A8577');
      final encontrados = <String>[];
      for (final archivo in Directory('lib').listSync(recursive: true)) {
        if (archivo is! File || !archivo.path.endsWith('.dart')) continue;
        final lineas = archivo.readAsLinesSync();
        for (var i = 0; i < lineas.length; i++) {
          // Los bordes son líneas, no letras: esos pueden ser claros.
          if (lineas[i].contains('Border')) continue;
          if (claro.hasMatch(lineas[i])) {
            encontrados.add('${archivo.path}:${i + 1}');
          }
        }
      }
      expect(encontrados, isEmpty);
    });
  });
}
