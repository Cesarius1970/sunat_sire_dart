// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Tipos de operación o ajuste en los registros SIRE de SUNAT.
enum SireCatalogoTipoAjuste {
  inclusion(codigo: '0', descripcion: 'Inclusión de comprobante no propuesto'),
  exclusion(codigo: '1', descripcion: 'Exclusión de comprobante propuesto'),
  modificacion(codigo: '2', descripcion: 'Modificación de comprobante propuesto'),
  ajustePosterior(codigo: '3', descripcion: 'Ajuste posterior a periodo cerrado');

  final String codigo;
  final String descripcion;

  const SireCatalogoTipoAjuste({
    required this.codigo,
    required this.descripcion,
  });

  static SireCatalogoTipoAjuste? porCodigo(String? codigo) {
    if (codigo == null) return null;
    final normalizado = codigo.trim();
    for (final tipo in SireCatalogoTipoAjuste.values) {
      if (tipo.codigo == normalizado) return tipo;
    }
    return null;
  }
}
