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
/// Estructura oficial de 33 caracteres (+2 opcionales de correlativo cuando `CC=03`):
/// `LE` + `[RUC(11)]` + `[YYYYMM(6)]` + `00` + `[COD_LIBRO(6)]` + `[CC(2)]` + `[O(1)]` + `[I(1)]` + `[M(1)]` + `2` + `[NN(2)?]`
class SireNomenclaturaArchivo {
  /// Genera el nombre del archivo para envío o reemplazo (ej. `LE2060000000120260900140400021112.zip`).
  static String generarNombreArchivo({
    required String ruc,
    required String periodoTributario, // YYYYMM
    required SireTipoLibro tipoLibro,
    String codigoOperacion = '02', // CC: 01=Acepta, 02=Reemplaza, 03=Ajustes posteriores
    String indicadorOperacion = '1', // O: 1=Operativa, 0=Cierre RUC, 2=Cierre libro
    bool conContenido = true, // I: 1=Con info, 0=Sin info
    String codigoMoneda = '1', // M: 1=Soles, 2=Dólares
    String? correlativoAjuste, // NN opcional (2 dígitos) para CC=03
    String extension = 'zip',
  }) {
    final rucLimpio = ruc.trim().padLeft(11, '0');
    final periodoLimpio =
        periodoTributario.trim().replaceAll('-', '').replaceAll('/', '');
    final cc = codigoOperacion.trim().padLeft(2, '0');
    final op = indicadorOperacion.trim().isEmpty ? '1' : indicadorOperacion.trim()[0];
    final indContenido = conContenido ? '1' : '0';
    final mon = codigoMoneda.trim().isEmpty ? '1' : codigoMoneda.trim()[0];
    final correlativo = (correlativoAjuste != null && correlativoAjuste.trim().isNotEmpty)
        ? correlativoAjuste.trim().padLeft(2, '0')
        : '';

    final base = 'LE$rucLimpio${periodoLimpio}00${tipoLibro.codigo}'
        '$cc$op$indContenido${mon}2$correlativo';

    return extension.isEmpty ? base : '$base.$extension';
  }
}
