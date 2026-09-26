// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Catálogo de dependencias de Aduanas de SUNAT (empleado en importaciones DUA/DAM en RCE).
enum SireCatalogoAduana {
  maritimaCallao(codigo: '118', descripcion: 'Marítima del Callao'),
  aereaCallao(codigo: '235', descripcion: 'Aérea y Postal del Callao'),
  paita(codigo: '046', descripcion: 'Paita'),
  matarani(codigo: '141', descripcion: 'Matarani'),
  tacna(codigo: '172', descripcion: 'Tacna'),
  salaverry(codigo: '028', descripcion: 'Salaverry'),
  ilo(codigo: '163', descripcion: 'Ilo'),
  cuzco(codigo: '190', descripcion: 'Cusco'),
  pucallpa(codigo: '217', descripcion: 'Pucallpa'),
  iquitos(codigo: '226', descripcion: 'Iquitos'),
  tumbes(codigo: '019', descripcion: 'Tumbes'),
  puno(codigo: '181', descripcion: 'Puno');

  final String codigo;
  final String descripcion;

  const SireCatalogoAduana({
    required this.codigo,
    required this.descripcion,
  });

  static SireCatalogoAduana? porCodigo(String? codigo) {
    if (codigo == null) return null;
    final normalizado = codigo.trim().padLeft(3, '0');
    for (final aduana in SireCatalogoAduana.values) {
      if (aduana.codigo == normalizado) return aduana;
    }
    return null;
  }
}
