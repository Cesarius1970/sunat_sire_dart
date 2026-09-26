// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'package:sunat_sire_dart/sunat_sire_dart.dart';

void main() async {
  print('=== Ejemplo de uso de sunat_sire_dart ===');

  // 1. Configurar credenciales de acceso SOL y API SUNAT
  const credenciales = SireCredenciales(
    ruc: '20600000001',
    usuarioSol: 'MODDATOS',
    claveSol: 'moddatos',
    clientId: 'test-client-id',
    clientSecret: 'test-client-secret',
  );

  // 2. Inicializar cliente en entorno de Pruebas (Beta)
  final clienteSire = SireCliente.pruebas(credenciales: credenciales);

  print('Cliente inicializado en entorno: ${clienteSire.configuracion.entorno.nombre}');
  print('URL SIRE: ${clienteSire.configuracion.urlSire}');

  // 3. Generación de nombres de archivo oficiales según RS 112-2021
  final nombreArchivoRvie = SireNomenclaturaArchivo.generarNombreArchivo(
    ruc: credenciales.ruc,
    periodoTributario: '202609',
    tipoLibro: SireTipoLibro.rvie,
  );
  print('Nombre oficial de archivo RVIE: $nombreArchivoRvie');

  // 4. Ejemplo de empaquetado de trama estructurada para reemplazo
  const comprobante = SireComprobante(
    numCar: '2060000000101F001000000011',
    numRuc: '20600000001',
    codTipoCpe: '01',
    numSerie: 'F001',
    numCpe: '1',
    fecEmision: '2026-09-01',
    codDocIdentidad: '6',
    numDocIdentidad: '20123456789',
    nomRazonSocial: 'CLIENTE EJEMPLO SAC',
    mtoBiGravada: 1000.0,
    mtoIgv: 180.0,
    mtoTotal: 1180.0,
  );

  final trama = SireGeneradorTrama.generarTramaRvie([comprobante]);
  print('Línea de trama RVIE generada:\n$trama');

  // 5. Manejo seguro de certificados:
  // En Pruebas, si no se envía certificado, el cliente inyecta automáticamente el Mock
  final certMock = SireCertificadoDigital.mockPruebas();
  print('Certificado mock activo: ${certMock.esMock}');

  print('\nEjemplo completado exitosamente.');
  clienteSire.cerrar();
}
