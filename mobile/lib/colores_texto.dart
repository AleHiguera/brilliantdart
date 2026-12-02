import 'package:flutter/painting.dart';

/// Los grises de las letras que no son el texto principal. Son grises
/// sólidos y bastante oscuros para que se lean bien sobre las tarjetas claras
/// de todos los mapas (antes eran negros transparentes que se veían apenas).
abstract final class ColoresTexto {
  /// Texto secundario: explicaciones, etiquetas, «Mapa N», «Ronda N»...
  static const Color secundario = Color(0xFF3D3D3D);

  /// Lo que está apagado o ya no cuenta: mapas sin abrir, lugares ya
  /// ganados, puntos en cero. Más claro que [secundario], pero legible.
  static const Color tenue = Color(0xFF5C5C5C);

  /// Gris cálido del Salón de la Fama (puestos sin medalla y los «...»).
  static const Color salonFama = Color(0xFF5E5A4F);
}
