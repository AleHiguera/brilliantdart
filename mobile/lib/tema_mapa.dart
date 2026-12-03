import 'package:flutter/material.dart';
import 'package:brilliant_mobile/paleta_atardecer.dart';
import 'package:brilliant_mobile/colores_texto.dart';

/// Lo que se mueve detrás del tablero de un mapa con temática.
enum ParticulasMapa {
  ninguna,

  /// Copitos de nieve que caen.
  nieve,

  /// Brasitas de fuego que suben.
  brasas,

  /// Dulcecitos que caen girando.
  dulces,

  /// Hilos de slime que se estiran desde arriba hasta que la gota cae.
  slime,
}

/// Dónde se ve cuántos de los 6 números iniciales van colocados.
enum IndicadorIniciales {
  /// La rueda de 6 sectores de siempre.
  rueda,

  /// Un copo de nieve de 6 brazos.
  copo,

  /// Una llama de 6 lenguas de fuego.
  llama,

  /// Un dulce de menta de 6 franjas en espiral.
  menta,

  /// Un charco de slime con 6 gotas colgando.
  gota,
}

/// Quién sale en la tarjeta del ELO al terminar una partida.
enum NpcsElo {
  /// La moneda si subió y el personajito del menú triste si bajó.
  monito,

  /// El rey de hielo y su pingüino: festejan si subió y se ponen tristes si
  /// bajó.
  reyYPinguino,

  /// La princesa de fuego: brinca entre brasas si subió; si bajó, su llama se
  /// apaga un poco y llora bajo la nubecita.
  princesaFuego,

  /// La princesa de chicle y el mayordomo de menta: festejan si subió y se
  /// ponen tristes si bajó.
  princesaYMentita,

  /// La princesa de slime: brinca si subió; si bajó se aplasta, como
  /// derritiéndose, y llora.
  princesaSlime,
}

/// Cómo se ve cada mapa: su nombre y, si tiene, su temática (fondo, colores de
/// las tarjetas y de la barra, nieve o fuego...). Los colores del tablero no
/// cambian: eso es parte del juego.
class TemaMapa {
  const TemaMapa({
    required this.numero,
    required this.nombre,
    this.imagenFondo,
    this.veloFondo,
    this.tarjeta = PaletaAtardecer.tarjeta,
    this.bordeTarjeta = PaletaAtardecer.borde,
    this.sombraTarjeta = PaletaAtardecer.sombra,
    this.barra = PaletaAtardecer.barra,
    this.lineaBarra = PaletaAtardecer.lineaBarra,
    this.tarjetaDestacada = PaletaAtardecer.tarjetaDestacada,
    this.botonRedondo = PaletaAtardecer.botonRedondo,
    this.particulas = ParticulasMapa.ninguna,
    this.indicador = IndicadorIniciales.rueda,
    this.npcsElo = NpcsElo.monito,
    this.icono,
    this.colorIcono = ColoresTexto.secundario,
    this.colorCielo = const Color(0xFFF7B98A),
  });

  final int numero;

  /// Cómo se llama el mapa en toda la app.
  final String nombre;

  /// Fondo propio del tablero; null usa el de la app.
  final String? imagenFondo;
  final LinearGradient? veloFondo;

  final Color tarjeta;
  final Color bordeTarjeta;
  final Color sombraTarjeta;
  final LinearGradient barra;
  final Color lineaBarra;

  /// La tarjeta del mapa en el menú y su flecha.
  final LinearGradient tarjetaDestacada;
  final LinearGradient botonRedondo;

  final ParticulasMapa particulas;
  final IndicadorIniciales indicador;

  /// Quién sale en la tarjeta del ELO al terminar la partida.
  final NpcsElo npcsElo;

  /// El dibujito junto a «Mapa N» en el menú (un copito, una llama...).
  final IconData? icono;
  final Color colorIcono;

  /// El color del cielo de su fondo: se ve mientras carga la imagen.
  final Color colorCielo;

  /// Si caen copitos de nieve detrás del tablero.
  bool get nieve => particulas == ParticulasMapa.nieve;

  /// Si suben brasitas de fuego detrás del tablero.
  bool get brasas => particulas == ParticulasMapa.brasas;

  /// Si los 6 números iniciales se llenan en un copo de nieve.
  bool get copoDeNieve => indicador == IndicadorIniciales.copo;

  /// Si los 6 números iniciales se encienden en una llama.
  bool get llama => indicador == IndicadorIniciales.llama;

  /// Si caen dulcecitos detrás del tablero.
  bool get dulces => particulas == ParticulasMapa.dulces;

  /// Si los 6 números iniciales se pintan en un dulce de menta.
  bool get menta => indicador == IndicadorIniciales.menta;

  /// Si cuelga y cae slime detrás del tablero.
  bool get slime => particulas == ParticulasMapa.slime;

  /// Si los 6 números iniciales se llenan en gotas de slime.
  bool get gota => indicador == IndicadorIniciales.gota;

  /// Si el mapa tiene un nombre propio (no solo «Mapa N»).
  bool get tieneNombrePropio => nombre != 'Mapa $numero';

  /// El Mapa 1: el Reino Helado, en azules y blancos.
  static const TemaMapa reinoHelado = TemaMapa(
    numero: 1,
    nombre: 'Reino Helado',
    imagenFondo: 'assets/imagenes/fondo_reino_helado.jpg',
    veloFondo: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x40FFFFFF), Color(0x26E6F4FF)],
    ),
    tarjeta: ColoresHielo.tarjeta,
    bordeTarjeta: ColoresHielo.borde,
    sombraTarjeta: ColoresHielo.sombra,
    barra: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xF2EAF7FF), Color(0xF2C6E7FB)],
    ),
    lineaBarra: Color(0x8064A8D8),
    tarjetaDestacada: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xF5FFFFFF), Color(0xEBD4ECFB)],
    ),
    botonRedondo: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF6CC4F0), ColoresHielo.azul],
    ),
    particulas: ParticulasMapa.nieve,
    indicador: IndicadorIniciales.copo,
    npcsElo: NpcsElo.reyYPinguino,
    icono: Icons.ac_unit,
    colorIcono: ColoresHielo.azul,
    colorCielo: Color(0xFF5BB8F0),
  );

  /// El Mapa 2: el Reino del Fuego, en rojos, naranjas y amarillos.
  static const TemaMapa reinoDelFuego = TemaMapa(
    numero: 2,
    nombre: 'Reino del Fuego',
    imagenFondo: 'assets/imagenes/fondo_reino_fuego.jpg',
    // Un velo cálido y ligero: el dibujo ya es oscuro y se ve bien.
    veloFondo: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x1FFFB066), Color(0x14FF7A2E)],
    ),
    tarjeta: ColoresFuego.tarjeta,
    bordeTarjeta: ColoresFuego.borde,
    sombraTarjeta: ColoresFuego.sombra,
    barra: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xF2FFD9A8), Color(0xF2FFB38A)],
    ),
    lineaBarra: Color(0x99C8431E),
    tarjetaDestacada: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xF5FFF6E5), Color(0xEBFFCFA3)],
    ),
    botonRedondo: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFFA23A), ColoresFuego.rojo],
    ),
    particulas: ParticulasMapa.brasas,
    indicador: IndicadorIniciales.llama,
    npcsElo: NpcsElo.princesaFuego,
    icono: Icons.local_fire_department,
    colorIcono: ColoresFuego.naranja,
    colorCielo: Color(0xFF8E1C12),
  );

  /// El Mapa 3: el Reino Dulce, en rosas, lilas y menta pastel.
  static const TemaMapa reinoDulce = TemaMapa(
    numero: 3,
    nombre: 'Reino Dulce',
    imagenFondo: 'assets/imagenes/fondo_reino_dulce.jpg',
    veloFondo: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x33FFFFFF), Color(0x1AFFE6F2)],
    ),
    tarjeta: ColoresDulce.tarjeta,
    bordeTarjeta: ColoresDulce.borde,
    sombraTarjeta: ColoresDulce.sombra,
    barra: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xF2FFDCEE), Color(0xF2EBDDFF)],
    ),
    lineaBarra: Color(0x99E07AB0),
    tarjetaDestacada: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xF5FFF5FA), Color(0xEBFFD3E8)],
    ),
    botonRedondo: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF9BCB), ColoresDulce.rosa],
    ),
    particulas: ParticulasMapa.dulces,
    indicador: IndicadorIniciales.menta,
    npcsElo: NpcsElo.princesaYMentita,
    icono: Icons.icecream,
    colorIcono: ColoresDulce.rosa,
    colorCielo: Color(0xFFA6DDE3),
  );

  /// El Mapa 4: el Reino de Slime, en verdes limón y oliva.
  static const TemaMapa reinoSlime = TemaMapa(
    numero: 4,
    nombre: 'Reino de Slime',
    imagenFondo: 'assets/imagenes/fondo_reino_slime.jpg',
    veloFondo: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0x26FFFFE6), Color(0x14F2FFCC)],
    ),
    tarjeta: ColoresSlime.tarjeta,
    bordeTarjeta: ColoresSlime.borde,
    sombraTarjeta: ColoresSlime.sombra,
    barra: LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: [Color(0xF2F1F8C8), Color(0xF2D4EA8E)],
    ),
    lineaBarra: Color(0x998AAE2A),
    tarjetaDestacada: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xF5FBFDEB), Color(0xEBDCEFA0)],
    ),
    botonRedondo: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFB8D94A), ColoresSlime.verde],
    ),
    particulas: ParticulasMapa.slime,
    indicador: IndicadorIniciales.gota,
    npcsElo: NpcsElo.princesaSlime,
    icono: Icons.water_drop,
    colorIcono: ColoresSlime.verde,
    colorCielo: Color(0xFF7D7A3C),
  );

  /// El tema del mapa con ese número.
  static TemaMapa de(int numero) => switch (numero) {
    1 => reinoHelado,
    2 => reinoDelFuego,
    3 => reinoDulce,
    4 => reinoSlime,
    _ => TemaMapa(numero: numero, nombre: 'Mapa $numero'),
  };

  /// El tema de la pantalla en que se está; null fuera de un mapa.
  static TemaMapa? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AlcanceTemaMapa>()?.tema;
}

/// Los colores del Reino Helado.
abstract final class ColoresHielo {
  /// Tarjetas: blanco hielo, casi opacas.
  static const Color tarjeta = Color(0xEBF4FAFF);
  static const Color borde = Color(0xFFB9DDF5);
  static const Color sombra = Color(0x332A7AB8);

  /// Azul hielo de los detalles.
  static const Color azul = Color(0xFF2A8BD0);

  /// Azul muy claro de lo que falta por llenar.
  static const Color vacio = Color(0xFFD9ECF8);
}

/// Los colores del Reino del Fuego.
abstract final class ColoresFuego {
  /// Tarjetas: crema de brasa, casi opacas, para leerse sobre el rojo.
  static const Color tarjeta = Color(0xF0FFF3E6);
  static const Color borde = Color(0xFFF2A469);
  static const Color sombra = Color(0x667A1408);

  /// Naranja de las llamas.
  static const Color naranja = Color(0xFFF2711C);

  /// Rojo fuego de los contornos y detalles.
  static const Color rojo = Color(0xFFC8341A);

  /// Lo que todavía no se enciende: durazno muy claro.
  static const Color apagado = Color(0xFFFFE3CC);
}

/// Los colores del Reino Dulce.
abstract final class ColoresDulce {
  /// Tarjetas: blanco rosado de merengue, casi opacas.
  static const Color tarjeta = Color(0xF0FFF5FA);
  static const Color borde = Color(0xFFF5A9CF);
  static const Color sombra = Color(0x55B04A86);

  /// Rosa chicle de los detalles.
  static const Color rosa = Color(0xFFE0468F);

  /// Rojo menta de las franjas y contornos del dulce.
  static const Color menta = Color(0xFFD7263D);

  /// Lo que todavía no se pinta: rosita muy claro.
  static const Color vacio = Color(0xFFFFE4EF);
}

/// Los colores del Reino de Slime.
abstract final class ColoresSlime {
  /// Tarjetas: crema limón muy claro, casi opacas.
  static const Color tarjeta = Color(0xF0F8FCE6);
  static const Color borde = Color(0xFFB5CC4A);
  static const Color sombra = Color(0x553F5410);

  /// Verde slime de los detalles.
  static const Color verde = Color(0xFF6E9A1E);

  /// Verde oliva oscuro de los contornos.
  static const Color contorno = Color(0xFF55741A);

  /// El slime que cae: verde limón brillante.
  static const Color baba = Color(0xFFB6D93A);

  /// Lo que todavía no se llena: limón muy claro.
  static const Color vacio = Color(0xFFEEF6CC);
}

/// Pone el tema de un mapa a todo lo que va dentro (tarjetas, barra...).
class AlcanceTemaMapa extends InheritedWidget {
  const AlcanceTemaMapa({super.key, required this.tema, required super.child});

  final TemaMapa tema;

  @override
  bool updateShouldNotify(AlcanceTemaMapa anterior) => anterior.tema != tema;
}
