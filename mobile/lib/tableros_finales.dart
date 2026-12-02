import 'package:flutter/material.dart';
import 'package:brilliantdart/clasificacion.dart';
import 'package:brilliantdart/mapa.dart';
import 'package:brilliantdart/tablero_texto.dart';
import 'package:brilliant_mobile/colores_zonas.dart';
import 'package:brilliant_mobile/podio_salon_fama.dart' show Medalla;
import 'package:brilliant_mobile/tabla_puntos_partida.dart';
import 'package:brilliant_mobile/colores_texto.dart';

/// Al terminar la partida, el tablero de cada jugador tal como quedó, el
/// propio incluido. Van en el orden de la clasificación; quien abandonó sin
/// puntos va al final.
class TablerosFinales extends StatelessWidget {
  const TablerosFinales({
    super.key,
    required this.mapa,
    required this.tableros,
    required this.puestos,
    required this.usuario,
  });

  final Mapa mapa;

  /// Jugador → su tablero (ver [TableroTexto]).
  final Map<String, String> tableros;
  final List<Puesto> puestos;
  final String? usuario;

  /// Cada tablero con lo que se dice debajo de su nombre, en orden.
  List<({String jugador, String detalle, int? lugar, bool salio, bool gano})>
  get _enOrden {
    final conPuesto = {for (final puesto in puestos) puesto.jugador: puesto};
    String detalle(Puesto puesto) => puesto.salio
        ? 'Abandonó · ${puesto.puntos} pts'
        : '${ordinalDeLugar(puesto.lugar)} lugar · ${puesto.puntos} pts';
    return [
      for (final puesto in puestos)
        if (tableros.containsKey(puesto.jugador))
          (
            jugador: puesto.jugador,
            detalle: detalle(puesto),
            lugar: puesto.lugar,
            salio: puesto.salio,
            gano: puesto.lugar == 1 && !puesto.salio,
          ),
      for (final jugador in tableros.keys)
        if (!conPuesto.containsKey(jugador))
          (
            jugador: jugador,
            detalle: 'Abandonó · 0 pts',
            lugar: null,
            salio: true,
            gano: false,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final enOrden = _enOrden;
    if (enOrden.isEmpty) return const SizedBox.shrink();

    return Column(
      key: const Key('tableros-finales'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _TituloSeccion(),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, limites) {
            const separacion = 12.0;
            final columnas = limites.maxWidth >= 520 ? 3 : 2;
            final ancho =
                (limites.maxWidth - separacion * (columnas - 1)) / columnas;
            return Wrap(
              spacing: separacion,
              runSpacing: separacion,
              children: [
                for (final tablero in enOrden)
                  SizedBox(
                    width: ancho,
                    child: _TarjetaTablero(
                      mapa: mapa,
                      jugador: tablero.jugador,
                      detalle: tablero.detalle,
                      lugar: tablero.lugar,
                      salio: tablero.salio,
                      gano: tablero.gano,
                      soyYo: tablero.jugador == usuario,
                      numeros: TableroTexto.leer(tableros[tablero.jugador]!)!,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// «Así quedaron los tableros», con un icono y una línea suave a cada lado.
class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion();

  static const Color color = Color(0xFF5A4A2A);
  static const Color dorado = Color(0xFFC9A85C);

  @override
  Widget build(BuildContext context) {
    Widget linea({required bool haciaLaDerecha}) => Expanded(
      child: Container(
        height: 1.5,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: haciaLaDerecha
                ? const [Color(0x00C9A85C), dorado]
                : const [dorado, Color(0x00C9A85C)],
          ),
        ),
      ),
    );
    return Row(
      key: const Key('titulo-tableros-finales'),
      children: [
        linea(haciaLaDerecha: true),
        const SizedBox(width: 10),
        const Icon(Icons.grid_view_rounded, size: 18, color: color),
        const SizedBox(width: 6),
        // En pantallas angostas el texto se acomoda en vez de desbordarse.
        const Flexible(
          flex: 4,
          child: Text(
            'Así quedaron los tableros',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 10),
        linea(haciaLaDerecha: false),
      ],
    );
  }
}

/// La tarjeta de un jugador: arriba su insignia, nombre, lugar y puntos;
/// abajo su tablero en un marco oscuro.
class _TarjetaTablero extends StatelessWidget {
  const _TarjetaTablero({
    required this.mapa,
    required this.jugador,
    required this.detalle,
    required this.lugar,
    required this.salio,
    required this.gano,
    required this.soyYo,
    required this.numeros,
  });

  final Mapa mapa;
  final String jugador;
  final String detalle;

  /// Su lugar en la clasificación; null si abandonó sin puntos.
  final int? lugar;
  final bool salio;
  final bool gano;
  final bool soyYo;
  final List<int?> numeros;

  /// El borde de mi tablero.
  static const Color bordeMio = Color(0xFF4F8EDB);

  /// El borde de los demás.
  static const Color bordeNormal = Color(0xFFE4DCCB);

  /// Oro, plata o bronce para los tres primeros (si no abandonaron).
  Medalla? get medalla {
    final lugar = this.lugar;
    return salio || lugar == null ? null : Medalla.deLugar(lugar);
  }

  /// Dorado para quien ganó, azul para el mío, suave los demás.
  Color get colorBorde => gano
      ? Medalla.oro.fuerte
      : soyYo
      ? bordeMio
      : bordeNormal;

  @override
  Widget build(BuildContext context) {
    final medalla = this.medalla;

    return Container(
      key: Key('tablero-final-$jugador'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorBorde, width: gano || soyYo ? 2 : 1),
        boxShadow: [
          BoxShadow(
            color: gano ? const Color(0x40D4A017) : const Color(0x1A000000),
            blurRadius: gano ? 12 : 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // El encabezado, teñido con el color de su medalla.
          Container(
            key: Key('encabezado-tablero-$jugador'),
            padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  medalla?.claro ?? const Color(0xFFF4F1EA),
                  Colors.white,
                ],
              ),
            ),
            child: Row(
              children: [
                _Insignia(
                  key: Key('insignia-$jugador'),
                  medalla: medalla,
                  gano: gano,
                  salio: salio,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        soyYo ? '@$jugador (tú)' : '@$jugador',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2A2620),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        detalle,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: medalla?.texto ?? ColoresTexto.secundario,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: TableroMini(mapa: mapa, numeros: numeros),
          ),
        ],
      ),
    );
  }
}

/// El circulito junto al nombre: la copa para quien ganó, una medalla para
/// el 2.º y 3.º, una puerta para quien abandonó y una persona para los demás.
class _Insignia extends StatelessWidget {
  const _Insignia({
    super.key,
    required this.medalla,
    required this.gano,
    required this.salio,
  });

  final Medalla? medalla;
  final bool gano;
  final bool salio;

  @override
  Widget build(BuildContext context) {
    final medalla = this.medalla;
    final icono = gano
        ? Icons.emoji_events
        : salio
        ? Icons.logout_rounded
        : medalla != null
        ? Icons.military_tech
        : Icons.person_rounded;
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: medalla?.brillo,
        color: medalla == null
            ? (salio ? const Color(0xFFF3DCDC) : const Color(0xFFE6E2DA))
            : null,
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 3)],
      ),
      child: Icon(
        icono,
        size: 16,
        color: medalla != null
            ? Colors.white
            : salio
            ? const Color(0xFFB3261E)
            : ColoresTexto.tenue,
      ),
    );
  }
}

/// Un tablero pequeño: los colores del mapa con los números puestos, en un
/// marco oscuro y con las celdas como fichitas separadas para que resalten.
class TableroMini extends StatelessWidget {
  const TableroMini({super.key, required this.mapa, required this.numeros});

  final Mapa mapa;

  /// Celda por celda, fila por fila; null si está vacía.
  final List<int?> numeros;

  /// El marco oscuro alrededor de las celdas.
  static const Color colorMarco = Color(0xFF2E3140);

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        key: const Key('marco-tablero'),
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          color: colorMarco,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            for (var fila = 0; fila < TableroTexto.lado; fila++)
              Expanded(
                child: Row(
                  // Estirar: si no, una celda sin número se encoge a nada y
                  // no se ve el color de su zona.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var columna = 0;
                      columna < TableroTexto.lado;
                      columna++
                    )
                      Expanded(child: _celda(fila, columna)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _celda(int fila, int columna) {
    final color = coloresZonas[mapa.tipoEn(fila, columna)]!;
    final numero = numeros[fila * TableroTexto.lado + columna];
    final clara = color.computeLuminance() > 0.5;
    return Padding(
      padding: const EdgeInsets.all(0.9),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2.5),
        ),
        child: numero == null
            ? null
            : Center(
                child: FittedBox(
                  child: Padding(
                    padding: const EdgeInsets.all(1.5),
                    child: Text(
                      '$numero',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: clara ? const Color(0xFF2A2620) : Colors.white,
                        shadows: clara
                            ? null
                            : const [
                                Shadow(
                                  color: Color(0x55000000),
                                  offset: Offset(0, 0.6),
                                  blurRadius: 1,
                                ),
                              ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
