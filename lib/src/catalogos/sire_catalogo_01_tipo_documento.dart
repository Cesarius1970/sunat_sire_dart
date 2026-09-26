// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Catálogo 01 de SUNAT: Tipo de documento de identidad del contribuyente o cliente.
enum SireCatalogo01TipoDocumento {
  sinRuc(codigo: '0', descripcion: 'Doc. Trib. No Domiciliado Sin RUC', longitudExacta: null),
  dni(codigo: '1', descripcion: 'Documento Nacional de Identidad (DNI)', longitudExacta: 8),
  carnetExtranjeria(codigo: '4', descripcion: 'Carné de Extranjería', longitudExacta: 12),
  ruc(codigo: '6', descripcion: 'Registro Único de Contribuyentes (RUC)', longitudExacta: 11),
  pasaporte(codigo: '7', descripcion: 'Pasaporte', longitudExacta: 12),
  cedulaDiplomatica(codigo: 'A', descripcion: 'Cédula Diplomática de Identidad', longitudExacta: null),
  docPaisResidencia(codigo: 'B', descripcion: 'Doc. Identidad País Residencia No Domiciliado', longitudExacta: null),
  tin(codigo: 'C', descripcion: 'Tax Identification Number (TIN)', longitudExacta: null),
  inDoc(codigo: 'D', descripcion: 'Identification Number (IN)', longitudExacta: null),
  tam(codigo: 'E', descripcion: 'Tarjeta Andina de Migración (TAM)', longitudExacta: null),
  ptp(codigo: 'F', descripcion: 'Permiso Temporal de Permanencia (PTP)', longitudExacta: null),
  salvoconducto(codigo: 'G', descripcion: 'Salvoconducto', longitudExacta: null);

  /// Código oficial según Catálogo 01 SUNAT.
  final String codigo;

  /// Descripción legible del tipo de documento.
  final String descripcion;

  /// Longitud exacta de caracteres requerida, si aplica validación fija.
  final int? longitudExacta;

  const SireCatalogo01TipoDocumento({
    required this.codigo,
    required this.descripcion,
    required this.longitudExacta,
  });

  /// Busca el elemento correspondiente por [codigo], devolviendo `null` si no existe.
  static SireCatalogo01TipoDocumento? porCodigo(String? codigo) {
    if (codigo == null) return null;
    final normalizado = codigo.trim();
    for (final tipo in SireCatalogo01TipoDocumento.values) {
      if (tipo.codigo == normalizado) return tipo;
    }
    return null;
  }
}
