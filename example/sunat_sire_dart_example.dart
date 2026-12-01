// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'package:sunat_sire_dart/sunat_sire_dart.dart';

void main() {
  print('=== Ejemplo de uso de sunat_sire_dart v0.2.0 ===');

  // 1. Configurar credenciales de acceso SOL y API SUNAT
  const credenciales = SireCredenciales(
    ruc: '20600000001',
    usuarioSol: 'MODDATOS',
    claveSol: 'moddatos',
    clientId: 'test-client-id',
    clientSecret: 'test-client-secret',
  );

  // 2. Inicializar cliente (Producción o Pruebas con URL personalizada si se usa simulador)
  final clienteSire = SireCliente.pruebas(
    credenciales: credenciales,
    urlBaseSirePersonalizada: 'http://localhost:8080/v1/contribuyente/migeigv',
  );

  print('Cliente inicializado en entorno: ${clienteSire.configuracion.entorno.nombre}');
  print('URL SIRE: ${clienteSire.configuracion.urlSire}');

  // 3. Generación de nombres de archivo oficiales según RS 112-2021 (33 caracteres)
  final nombreArchivoRvie = SireNomenclaturaArchivo.generarNombreArchivo(
    ruc: credenciales.ruc,
    periodoTributario: '202609',
    tipoLibro: SireTipoLibro.rvie,
  );
  print('Nombre oficial de archivo RVIE (33 chars base): $nombreArchivoRvie');

  // 4. Ejemplo de trama estructurada RVIE con modelo especializado (Anexo 3)
  const comprobante = SireComprobanteRvie(
    numCar: '2060000000101F001000000011',
    numRuc: '20600000001',
    nomRazonSocialEmisor: 'MI EMPRESA DEMO SAC',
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

  // 5. En la API REST del SIRE, el certificado digital es opcional (OAuth 2.0 Bearer).
  // El adaptador SireCertificadoDigital sigue disponible para interoperar con sunat_cpe_dart.
  final certMock = SireCertificadoDigital.mockPruebas();
  print('Certificado mock activo (solo para entorno de pruebas): ${certMock.esMock}');

  print('\nEjemplo completado exitosamente.');
  clienteSire.cerrar();
}
