// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

/// Entornos de ejecución disponibles para la interacción con la API SIRE de SUNAT.
enum SireEntorno {
  /// Entorno de Pruebas (Beta) de SUNAT para homologación y validación técnica.
  ///
  /// Nota: SUNAT no mantiene un servidor Beta público estable equivalente al de CPE
  /// para el SIRE (`api-sire-beta.sunat.gob.pe`). Para pruebas reales o locales,
  /// configure `urlBaseSirePersonalizada` en `SireConfiguracion` o utilice un `MockClient`.
  pruebas(
    nombre: 'Pruebas (Beta)',
    urlSeguridad: 'https://api-seguridad.sunat.gob.pe/v1/clientessol',
    urlSire: 'https://api-sire-beta.sunat.gob.pe/v1/contribuyente/migeigv',
    esProduccion: false,
  ),

  /// Entorno oficial de Producción para presentación de libros electrónicos.
  produccion(
    nombre: 'Producción',
    urlSeguridad: 'https://api-seguridad.sunat.gob.pe/v1/clientessol',
    urlSire: 'https://api-sire.sunat.gob.pe/v1/contribuyente/migeigv',
    esProduccion: true,
  );

  /// Nombre legible del entorno.
  final String nombre;

  /// URL base para obtención de tokens OAuth 2.0.
  final String urlSeguridad;

  /// URL base para el consumo de los endpoints SIRE (RVIE / RCE).
  final String urlSire;

  /// Indica si el entorno corresponde a Producción real.
  final bool esProduccion;

  const SireEntorno({
    required this.nombre,
    required this.urlSeguridad,
    required this.urlSire,
    required this.esProduccion,
  });
}
