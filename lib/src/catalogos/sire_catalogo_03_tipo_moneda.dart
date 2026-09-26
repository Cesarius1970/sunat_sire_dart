// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Catálogo 03 de SUNAT: Códigos de Moneda estándar internacional ISO 4217.
enum SireCatalogo03TipoMoneda {
  pen(codigo: 'PEN', descripcion: 'Sol Peruano', simbolo: 'S/'),
  usd(codigo: 'USD', descripcion: 'Dólar Estadounidense', simbolo: r'$'),
  eur(codigo: 'EUR', descripcion: 'Euro', simbolo: '€'),
  gbp(codigo: 'GBP', descripcion: 'Libra Esterlina', simbolo: '£'),
  jpy(codigo: 'JPY', descripcion: 'Yen Japonés', simbolo: '¥'),
  chf(codigo: 'CHF', descripcion: 'Franco Suizo', simbolo: 'CHF'),
  cad(codigo: 'CAD', descripcion: 'Dólar Canadiense', simbolo: r'C$'),
  clp(codigo: 'CLP', descripcion: 'Peso Chileno', simbolo: r'CLP$'),
  brl(codigo: 'BRL', descripcion: 'Real Brasileño', simbolo: r'R$'),
  cop(codigo: 'COP', descripcion: 'Peso Colombiano', simbolo: r'COL$');

  /// Código ISO 4217 de 3 letras.
  final String codigo;

  /// Descripción de la moneda.
  final String descripcion;

  /// Símbolo monetario común.
  final String simbolo;

  const SireCatalogo03TipoMoneda({
    required this.codigo,
    required this.descripcion,
    required this.simbolo,
  });

  /// Busca por código ISO de moneda ignorando mayúsculas y minúsculas.
  static SireCatalogo03TipoMoneda? porCodigo(String? codigo) {
    if (codigo == null) return null;
    final normalizado = codigo.trim().toUpperCase();
    for (final moneda in SireCatalogo03TipoMoneda.values) {
      if (moneda.codigo == normalizado) return moneda;
    }
    return null;
  }
}
