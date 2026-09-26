// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Tipos de libro electrónico gestionados por el SIRE.
enum SireTipoLibro {
  /// Registro de Ventas e Ingresos Electrónico (RVIE) - Código 140400.
  rvie(codigo: '140400', descripcion: 'Registro de Ventas e Ingresos Electrónico'),

  /// Registro de Compras Electrónico (RCE) - Código 080400.
  rce(codigo: '080400', descripcion: 'Registro de Compras Electrónico'),

  /// Registro de Compras de No Domiciliados - Código 080500.
  rceNoDomiciliados(codigo: '080500', descripcion: 'Registro de Compras No Domiciliados');

  final String codigo;
  final String descripcion;

  const SireTipoLibro({
    required this.codigo,
    required this.descripcion,
  });
}

/// Generador de nombres estandarizados de archivos para el SIRE según la R.S. N° 112-2021/SUNAT.
///
/// Estructura general de 33 caracteres:
/// `LE` + `[RUC(11)]` + `[YYYYMM(6)]` + `00` + `[COD_LIBRO(6)]` + `00` + `[COD_OPERA(2)]` + `[IND_CONTENIDO(1)]` + `[IND_MONEDA(1)]` + `[IND_SIRE(1)]` + `2`
class SireNomenclaturaArchivo {
  /// Genera el nombre del archivo de reemplazo o propuesta (ej. `LE206000000012026090014040000021112.zip`).
  static String generarNombreArchivo({
    required String ruc,
    required String periodoTributario, // YYYYMM
    required SireTipoLibro tipoLibro,
    String codigoOperacion = '02', // 02 = Reemplazo de propuesta
    bool conContenido = true,
    String codigoMoneda = '1', // 1 = Soles, 2 = Dólares
    String extension = 'zip',
  }) {
    final rucLimpio = ruc.trim().padLeft(11, '0');
    final periodoLimpio = periodoTributario.trim().replaceAll('-', '').replaceAll('/', '');
    final indContenido = conContenido ? '1' : '0';

    final base = 'LE$rucLimpio$periodoLimpio'
        '00${tipoLibro.codigo}'
        '00$codigoOperacion$indContenido$codigoMoneda'
        '12';

    return extension.isEmpty ? base : '$base.$extension';
  }
}
