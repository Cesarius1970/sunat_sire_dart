// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Estado de los comprobantes de pago dentro de las propuestas y registros SIRE.
enum SireCatalogoEstadoComprobante {
  anulado(codigo: '0', descripcion: 'Anulado'),
  activo(codigo: '1', descripcion: 'Activo / Válido'),
  rechazado(codigo: '2', descripcion: 'Rechazado'),
  noHabido(codigo: '3', descripcion: 'Sujeto No Habido');

  final String codigo;
  final String descripcion;

  const SireCatalogoEstadoComprobante({
    required this.codigo,
    required this.descripcion,
  });

  static SireCatalogoEstadoComprobante? porCodigo(String? codigo) {
    if (codigo == null) return null;
    final normalizado = codigo.trim();
    for (final estado in SireCatalogoEstadoComprobante.values) {
      if (estado.codigo == normalizado) return estado;
    }
    return null;
  }
}
