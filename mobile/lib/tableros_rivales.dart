import 'package:flutter/material.dart';
import 'package:brilliantdart/mapa.dart';
import 'package:brilliantdart/tablero_texto.dart';
import 'package:brilliant_mobile/colores_texto.dart';
import 'package:brilliant_mobile/tableros_finales.dart' show TableroMini;

/// Durante una partida multijugador, arriba del tablero propio: el tablero de
/// cada uno de los demás en miniatura, con su nombre y sus puntos. Al tocar
/// uno se ve en grande. Muestran cómo quedó cada tablero al terminar la ronda
/// anterior: se actualizan cada ronda, no al mover, para que nadie copie el
/// movimiento de otro.
class TablerosRivales extends StatelessWidget {
  const TablerosRivales({
    super.key,
    required this.mapa,
    required this.tableros,
    required this.puntos,
    required this.enPartida,
    required this.ronda,
  });

  final Mapa mapa;

  /// Jugador → su tablero (ver [TableroTexto]), en el orden en que entraron.
  final Map<String, String> tableros;

  /// Los puntos de cada jugador.
  final Map<String, int> puntos;

  /// Quienes siguen jugando; los demás abandonaron.
  final List<String> enPartida;

  /// La ronda en curso: los tableros son de cómo quedó la anterior.
  final int ronda;

  /// Lo alto de la tira.
  static const double alto = 112;

  /// El lado de cada tablerito.
  static const double ladoMini = 58;

  /// De cuándo son los tableros, para decirlo al verlos en grande.
  static String deCuando(int ronda) => ronda <= 1
      ? 'Así empezó su tablero'
      : 'Así iba al terminar la ronda ${ronda - 1}';

  @override
  Widget build(BuildContext context) {
    final legibles = [
      for (final MapEntry(key: jugador, value: texto) in tableros.entries)
        if (TableroTexto.leer(texto) case final numeros?) (jugador, numeros),
    ];
    if (legibles.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      key: const Key('tableros-rivales'),
      height: alto,
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 2),
          child: Row(
            children: [
              for (final (jugador, numeros) in legibles)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _MiniRival(
                    mapa: mapa,
                    jugador: jugador,
                    numeros: numeros,
                    puntos: puntos[jugador] ?? 0,
                    abandono: !enPartida.contains(jugador),
                    alTocar: () => mostrarTableroRival(
                      context,
                      mapa: mapa,
                      jugador: jugador,
                      numeros: numeros,
                      puntos: puntos[jugador] ?? 0,
                      abandono: !enPartida.contains(jugador),
                      ronda: ronda,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un tablerito con el nombre y los puntos debajo; se puede tocar.
class _MiniRival extends StatelessWidget {
  const _MiniRival({
    required this.mapa,
    required this.jugador,
    required this.numeros,
    required this.puntos,
    required this.abandono,
    required this.alTocar,
  });

  final Mapa mapa;
  final String jugador;
  final List<int?> numeros;
  final int puntos;
  final bool abandono;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ver el tablero de $jugador en grande',
      child: Material(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        elevation: 2,
        shadowColor: const Color(0x33000000),
        child: InkWell(
          key: Key('rival-$jugador'),
          borderRadius: BorderRadius.circular(10),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(5, 5, 5, 3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  // Quien abandonó se ve apagado, pero sus colores no cambian.
                  opacity: abandono ? 0.45 : 1,
                  child: SizedBox.square(
                    dimension: TablerosRivales.ladoMini,
                    child: TableroMini(mapa: mapa, numeros: numeros),
                  ),
                ),
                const SizedBox(height: 2),
                SizedBox(
                  width: TablerosRivales.ladoMini + 6,
                  child: Text(
                    '@$jugador',
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2A2620),
                    ),
                  ),
                ),
                Text(
                  abandono ? 'Abandonó' : '$puntos pts',
                  key: Key('rival-puntos-$jugador'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: abandono
                        ? const Color(0xFFB3261E)
                        : ColoresTexto.secundario,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Enseña el tablero de [jugador] en grande, en una ventanita.
Future<void> mostrarTableroRival(
  BuildContext context, {
  required Mapa mapa,
  required String jugador,
  required List<int?> numeros,
  required int puntos,
  required bool abandono,
  required int ronda,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final lado = (MediaQuery.sizeOf(context).width * 0.78).clamp(
        200.0,
        420.0,
      );
      return Dialog(
        key: const Key('rival-ampliado'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.person_rounded,
                    size: 22,
                    color: ColoresTexto.secundario,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '@$jugador',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: abandono
                          ? const Color(0xFFF3DCDC)
                          : const Color(0xFFFFF1C2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      abandono ? 'Abandonó' : '$puntos pts',
                      key: const Key('rival-ampliado-puntos'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: abandono
                            ? const Color(0xFFB3261E)
                            : const Color(0xFF6B4E00),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  TablerosRivales.deCuando(ronda),
                  key: const Key('rival-ampliado-cuando'),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: ColoresTexto.secundario,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox.square(
                dimension: lado,
                child: TableroMini(mapa: mapa, numeros: numeros),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const Key('rival-ampliado-cerrar'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cerrar'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
