// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Catálogo 07 de SUNAT: Códigos de tipo de afectación al IGV (Impuesto General a las Ventas).
enum SireCatalogo07TipoAfectacionIgv {
  gravadoOperacionOnerosa(codigo: '10', descripcion: 'Gravado - Operación Onerosa', esGravado: true),
  gravadoRetiroPremio(codigo: '11', descripcion: 'Gravado - Retiro por premio', esGravado: true),
  gravadoRetiroDonacion(codigo: '12', descripcion: 'Gravado - Retiro por donación', esGravado: true),
  gravadoRetiro(codigo: '13', descripcion: 'Gravado - Retiro', esGravado: true),
  gravadoRetiroPublicidad(codigo: '14', descripcion: 'Gravado - Retiro por publicidad', esGravado: true),
  gravadoBonificaciones(codigo: '15', descripcion: 'Gravado - Bonificaciones', esGravado: true),
  gravadoRetiroTrabajadores(codigo: '16', descripcion: 'Gravado - Retiro por entrega a trabajadores', esGravado: true),
  gravadoIvap(codigo: '17', descripcion: 'Gravado - IVAP', esGravado: true),
  exoneradoOperacionOnerosa(codigo: '20', descripcion: 'Exonerado - Operación Onerosa', esGravado: false),
  exoneradoTransferenciaGratuita(codigo: '21', descripcion: 'Exonerado - Transferencia Gratuita', esGravado: false),
  inafectoOperacionOnerosa(codigo: '30', descripcion: 'Inafecto - Operación Onerosa', esGravado: false),
  inafectoRetiroBonificacion(codigo: '31', descripcion: 'Inafecto - Retiro por Bonificación', esGravado: false),
  inafectoRetiro(codigo: '32', descripcion: 'Inafecto - Retiro', esGravado: false),
  inafectoRetiroMuestrasMedicas(codigo: '33', descripcion: 'Inafecto - Retiro por Muestras Médicas', esGravado: false),
  inafectoRetiroConvenioColectivo(codigo: '34', descripcion: 'Inafecto - Retiro por Convenio Colectivo', esGravado: false),
  inafectoRetiroPremio(codigo: '35', descripcion: 'Inafecto - Retiro por premio', esGravado: false),
  inafectoRetiroPublicidad(codigo: '36', descripcion: 'Inafecto - Retiro por publicidad', esGravado: false),
  inafectoTransferenciaGratuita(codigo: '37', descripcion: 'Inafecto - Transferencia Gratuita', esGravado: false),
  exportacionBienesServicios(codigo: '40', descripcion: 'Exportación de Bienes o Servicios', esGravado: false);

  /// Código de afectación de dos dígitos.
  final String codigo;

  /// Descripción tributaria de la afectación.
  final String descripcion;

  /// Indica si la operación está sujeta a débito fiscal de IGV.
  final bool esGravado;

  const SireCatalogo07TipoAfectacionIgv({
    required this.codigo,
    required this.descripcion,
    required this.esGravado,
  });

  /// Busca por código numérico de afectación.
  static SireCatalogo07TipoAfectacionIgv? porCodigo(String? codigo) {
    if (codigo == null) return null;
    final normalizado = codigo.trim();
    for (final afectacion in SireCatalogo07TipoAfectacionIgv.values) {
      if (afectacion.codigo == normalizado) return afectacion;
    }
    return null;
  }
}
