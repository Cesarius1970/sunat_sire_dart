// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sunat_cpe_dart/sunat_cpe_dart.dart' as cpe;
import 'package:sunat_sire_dart/sunat_sire_dart.dart';
import 'package:test/test.dart';

void main() {
  group('Configuración y Credenciales', () {
    test('Validación de credenciales válidas e inválidas', () {
      const credencialesValidas = SireCredenciales(
        ruc: '20600000001',
        usuarioSol: 'MODDATOS',
        claveSol: 'moddatos',
        clientId: 'client-id-123',
        clientSecret: 'secret-456',
      );
      expect(credencialesValidas.sonValidas, isTrue);
      expect(credencialesValidas.usuarioCompuesto, equals('20600000001MODDATOS'));

      const credencialesInvalidas = SireCredenciales(
        ruc: '123',
        usuarioSol: '',
        claveSol: '',
        clientId: '',
        clientSecret: '',
      );
      expect(credencialesInvalidas.sonValidas, isFalse);
    });

    test('Entorno Producción vs Pruebas', () {
      expect(SireEntorno.produccion.esProduccion, isTrue);
      expect(SireEntorno.pruebas.esProduccion, isFalse);
      expect(SireEntorno.pruebas.urlSire, contains('beta'));
      expect(SireEntorno.produccion.urlSire, isNot(contains('beta')));
    });
  });

  group('Seguridad y Certificados Digitales', () {
    test('Certificado Mock permitido en Pruebas pero prohibido en Producción', () {
      final certMock = SireCertificadoDigital.mockPruebas();
      expect(certMock.esMock, isTrue);

      // En pruebas no debe lanzar error
      expect(
        () => certMock.validarParaEntorno(SireEntorno.pruebas),
        returnsNormally,
      );

      // En producción DEBE arrojar SireExcepcionCertificado
      expect(
        () => certMock.validarParaEntorno(SireEntorno.produccion),
        throwsA(isA<SireExcepcionCertificado>()),
      );
    });

    test('Interoperabilidad con sunat_cpe_dart', () {
      final cpeCert = cpe.CPE_CertificadoDigital.mockPruebas();
      final sireCert = SireCertificadoDigital.desdeCpeCertificado(cpeCert);

      expect(sireCert.esMock, isTrue);
      expect(sireCert.certificadoBase64, equals(cpeCert.certificadoBase64));

      final exportadoCpe = sireCert.aCpeCertificado();
      expect(exportadoCpe.esMock, isTrue);
    });
  });

  group('Catálogos SUNAT', () {
    test('Catálogo 01 Tipo de Documento', () {
      expect(SireCatalogo01TipoDocumento.porCodigo('6'), equals(SireCatalogo01TipoDocumento.ruc));
      expect(SireCatalogo01TipoDocumento.porCodigo('1'), equals(SireCatalogo01TipoDocumento.dni));
      expect(SireCatalogo01TipoDocumento.porCodigo('99'), isNull);
    });

    test('Catálogo 02 Tipo de Comprobante', () {
      expect(SireCatalogo02TipoComprobante.porCodigo('01'), equals(SireCatalogo02TipoComprobante.factura));
      expect(SireCatalogo02TipoComprobante.porCodigo('1'), equals(SireCatalogo02TipoComprobante.factura));
      expect(SireCatalogo02TipoComprobante.porCodigo('03'), equals(SireCatalogo02TipoComprobante.boletaDeVenta));
      expect(SireCatalogo02TipoComprobante.porCodigo('07'), equals(SireCatalogo02TipoComprobante.notaDeCredito));
    });

    test('Catálogo 03 Tipo de Moneda', () {
      expect(SireCatalogo03TipoMoneda.porCodigo('PEN'), equals(SireCatalogo03TipoMoneda.pen));
      expect(SireCatalogo03TipoMoneda.porCodigo('usd'), equals(SireCatalogo03TipoMoneda.usd));
    });

    test('Catálogo 07 Afectación al IGV', () {
      final gravado = SireCatalogo07TipoAfectacionIgv.porCodigo('10');
      expect(gravado, equals(SireCatalogo07TipoAfectacionIgv.gravadoOperacionOnerosa));
      expect(gravado?.esGravado, isTrue);

      final exonerado = SireCatalogo07TipoAfectacionIgv.porCodigo('20');
      expect(exonerado?.esGravado, isFalse);
    });
  });

  group('Generación de Nombres y Tramas (RS 112-2021)', () {
    test('Nomenclatura oficial de archivo SIRE', () {
      final nombre = SireNomenclaturaArchivo.generarNombreArchivo(
        ruc: '20600000001',
        periodoTributario: '202609',
        tipoLibro: SireTipoLibro.rvie,
        codigoOperacion: '02',
        extension: 'zip',
      );

      expect(nombre, equals('LE206000000012026090014040000021112.zip'));
    });

    test('Generador de trama y compresión/descompresión ZIP', () {
      const comprobante = SireComprobante(
        numCar: '2060000000101F001000000011',
        numRuc: '20600000001',
        codTipoCpe: '01',
        numSerie: 'F001',
        numCpe: '1',
        fecEmision: '2026-09-01',
        codDocIdentidad: '6',
        numDocIdentidad: '20123456789',
        nomRazonSocial: 'CLIENTE TEST SAC',
        mtoBiGravada: 100.0,
        mtoIgv: 18.0,
        mtoTotal: 118.0,
      );

      final trama = SireGeneradorTrama.generarTramaRvie([comprobante]);
      expect(trama, contains('20600000001'));
      expect(trama, contains('F001'));
      expect(trama, contains('118.00'));

      // Empaquetado ZIP y extracción
      final bytesZip = SireEmpaquetadorZip.comprimirTexto(
        contenidoTexto: trama,
        nombreArchivoTxt: 'LE206000000012026090014040000021112.txt',
      );
      expect(bytesZip, isNotEmpty);

      final textoExtraido = SireEmpaquetadorZip.extraerPrimerTxt(bytesZip);
      expect(textoExtraido, equals(trama));
    });
  });

  group('Servicios API y Manejo de Respuestas con Mock HTTP', () {
    const credenciales = SireCredenciales(
      ruc: '20600000001',
      usuarioSol: 'MODDATOS',
      claveSol: 'moddatos',
      clientId: 'client-test',
      clientSecret: 'secret-test',
    );

    test('Flujo de autenticación OAuth 2.0 y obtención de Token', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          return http.Response(
            jsonEncode({
              'access_token': 'test-bearer-token-12345',
              'token_type': 'bearer',
              'expires_in': 3600,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response('Not Found', 404);
      });

      const config = SireConfiguracion(
        credenciales: credenciales,
        entorno: SireEntorno.pruebas,
      );

      final auth = SireServicioAutenticacionImpl(config, clienteHttp: mockClient);
      final token = await auth.obtenerToken();

      expect(token.accessToken, equals('test-bearer-token-12345'));
      expect(token.estaExpirado, isFalse);
      expect(token.encabezadoAutorizacion, equals('bearer test-bearer-token-12345'));
    });

    test('Consulta y aceptación de propuesta RVIE', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          return http.Response(
            jsonEncode({
              'access_token': 'token-rvie-test',
              'token_type': 'bearer',
              'expires_in': 3600,
            }),
            200,
          );
        }
        if (request.url.path.contains('/comprobantes')) {
          return http.Response(
            jsonEncode({
              'registros': [
                {
                  'numCar': '2060000000101F001000000011',
                  'numRuc': '20600000001',
                  'codTipoCpe': '01',
                  'numSerie': 'F001',
                  'numCpe': '1',
                  'fecEmision': '2026-09-01',
                  'mtoBiGravada': 200.0,
                  'mtoIgv': 36.0,
                  'mtoTotal': 236.0,
                  'codEstado': '1',
                }
              ]
            }),
            200,
          );
        }
        if (request.url.path.contains('/aceptapropuesta')) {
          return http.Response(
            jsonEncode({
              'numTicket': '202609000000099',
              'codEstado': '01',
              'desEstado': 'En Proceso',
            }),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final cliente = SireCliente.pruebas(
        credenciales: credenciales,
        clienteHttp: mockClient,
      );

      // Consulta de comprobantes
      final respuesta = await cliente.rvie.consultarPropuesta(periodoTributario: '202609');
      expect(respuesta.esExitosa, isTrue);
      expect(respuesta.datos?.length, equals(1));
      expect(respuesta.datos?.first.numSerie, equals('F001'));
      expect(respuesta.datos?.first.mtoTotal, equals(236.0));

      // Aceptación de propuesta (usa mock en pruebas automáticamente)
      final respuestaTicket = await cliente.rvie.aceptarPropuesta(periodoTributario: '202609');
      expect(respuestaTicket.esExitosa, isTrue);
      expect(respuestaTicket.datos?.numTicket, equals('202609000000099'));
      expect(respuestaTicket.datos?.estaTerminado, isFalse);
    });

    test('Bloqueo estricto de certificado Mock en cliente de Producción', () async {
      final mockClient = MockClient((request) async {
        return http.Response('{}', 200);
      });

      final clienteProd = SireCliente.produccion(
        credenciales: credenciales,
        clienteHttp: mockClient,
      );

      // Enviar con certificado Mock en Producción DEBE fallar
      expect(
        () => clienteProd.rvie.reemplazarPropuesta(
          periodoTributario: '202609',
          comprobantes: [],
          certificado: SireCertificadoDigital.mockPruebas(),
        ),
        throwsA(isA<SireExcepcionCertificado>()),
      );

      // Enviar sin certificado en Producción para operación que lo exige DEBE fallar
      expect(
        () => clienteProd.rvie.reemplazarPropuesta(
          periodoTributario: '202609',
          comprobantes: [],
          certificado: null,
        ),
        throwsA(isA<SireExcepcionCertificado>()),
      );
    });
  });
}
