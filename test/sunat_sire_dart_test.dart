// Copyright (c) 2026, César A Vergara Buenaventura <cesarvergarab@gmail.com>.
// Todos los derechos reservados. Uso sujeto a la licencia en el archivo LICENSE.

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sunat_cpe_dart/sunat_cpe_dart.dart' as cpe;
import 'package:sunat_sire_dart/sunat_sire_dart.dart';
import 'package:test/test.dart';

void main() {
  const credenciales = SireCredenciales(
    ruc: '20600000001',
    usuarioSol: 'MODDATOS',
    claveSol: 'moddatos',
    clientId: 'client-test',
    clientSecret: 'secret-test',
  );

  group('Configuración y Credenciales', () {
    test('Validación de credenciales válidas e inválidas', () {
      expect(credenciales.sonValidas, isTrue);
      expect(credenciales.usuarioCompuesto, equals('20600000001MODDATOS'));

      const credencialesInvalidas = SireCredenciales(
        ruc: '123',
        usuarioSol: '',
        claveSol: '',
        clientId: '',
        clientSecret: '',
      );
      expect(credencialesInvalidas.sonValidas, isFalse);
    });

    test('Entorno Producción vs Pruebas y URLs personalizadas', () {
      expect(SireEntorno.produccion.esProduccion, isTrue);
      expect(SireEntorno.pruebas.esProduccion, isFalse);
      expect(SireEntorno.pruebas.urlSire, contains('beta'));
      expect(SireEntorno.produccion.urlSire, isNot(contains('beta')));

      const configPersonalizada = SireConfiguracion(
        credenciales: credenciales,
        entorno: SireEntorno.pruebas,
        urlBaseSirePersonalizada: 'http://localhost:8080/v1/contribuyente/migeigv',
        urlSeguridadPersonalizada: 'http://localhost:8080/v1/clientessol',
      );
      expect(
        configPersonalizada.urlSire,
        equals('http://localhost:8080/v1/contribuyente/migeigv'),
      );
      expect(
        configPersonalizada.urlSeguridad,
        equals('http://localhost:8080/v1/clientessol'),
      );
    });
  });

  group('Seguridad y Certificados Digitales', () {
    test('Certificado Mock permitido en Pruebas pero prohibido en Producción', () {
      final certMock = SireCertificadoDigital.mockPruebas();
      expect(certMock.esMock, isTrue);

      expect(
        () => certMock.validarParaEntorno(SireEntorno.pruebas),
        returnsNormally,
      );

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
      expect(SireCatalogo01TipoDocumento.porCodigo('6'),
          equals(SireCatalogo01TipoDocumento.ruc));
      expect(SireCatalogo01TipoDocumento.porCodigo('1'),
          equals(SireCatalogo01TipoDocumento.dni));
      expect(SireCatalogo01TipoDocumento.porCodigo('99'), isNull);
    });

    test('Catálogo 02 Tipo de Comprobante', () {
      expect(SireCatalogo02TipoComprobante.porCodigo('01'),
          equals(SireCatalogo02TipoComprobante.factura));
      expect(SireCatalogo02TipoComprobante.porCodigo('1'),
          equals(SireCatalogo02TipoComprobante.factura));
      expect(SireCatalogo02TipoComprobante.porCodigo('03'),
          equals(SireCatalogo02TipoComprobante.boletaDeVenta));
      expect(SireCatalogo02TipoComprobante.porCodigo('07'),
          equals(SireCatalogo02TipoComprobante.notaDeCredito));
    });

    test('Catálogo 03 Tipo de Moneda', () {
      expect(SireCatalogo03TipoMoneda.porCodigo('PEN'),
          equals(SireCatalogo03TipoMoneda.pen));
      expect(SireCatalogo03TipoMoneda.porCodigo('usd'),
          equals(SireCatalogo03TipoMoneda.usd));
    });

    test('Catálogo 07 Afectación al IGV', () {
      final gravado = SireCatalogo07TipoAfectacionIgv.porCodigo('10');
      expect(gravado,
          equals(SireCatalogo07TipoAfectacionIgv.gravadoOperacionOnerosa));
      expect(gravado?.esGravado, isTrue);

      final exonerado = SireCatalogo07TipoAfectacionIgv.porCodigo('20');
      expect(exonerado?.esGravado, isFalse);
    });
  });

  group('Generación de Nombres, Modelos Especializados y Tramas (RS 112-2021)', () {
    test('Nomenclatura oficial de 33 caracteres y correlativo de 35 en CC=03', () {
      final nombreBase = SireNomenclaturaArchivo.generarNombreArchivo(
        ruc: '20600000001',
        periodoTributario: '202609',
        tipoLibro: SireTipoLibro.rvie,
        codigoOperacion: '02',
        extension: '',
      );
      expect(nombreBase.length, equals(33));
      expect(nombreBase, equals('LE2060000000120260900140400021112'));

      final nombreZip = SireNomenclaturaArchivo.generarNombreArchivo(
        ruc: '20600000001',
        periodoTributario: '202609',
        tipoLibro: SireTipoLibro.rvie,
        codigoOperacion: '02',
        extension: 'zip',
      );
      expect(nombreZip, equals('LE2060000000120260900140400021112.zip'));

      final nombreAjuste = SireNomenclaturaArchivo.generarNombreArchivo(
        ruc: '20600000001',
        periodoTributario: '202609',
        tipoLibro: SireTipoLibro.rce,
        codigoOperacion: '03',
        correlativoAjuste: '01',
        extension: '',
      );
      expect(nombreAjuste.length, equals(35));
      expect(nombreAjuste, equals('LE206000000012026090008040003111201'));
    });

    test('Fechas DD/MM/YYYY, CAR y modelos especializados RVIE/RCE/NoDomiciliado', () {
      expect(SireComprobante.codPeriodoTributario('15/09/2026'), equals('202609'));
      expect(SireComprobante.codPeriodoTributario('2026-09-15'), equals('202609'));
      expect(SireComprobante.formatearFechaSunat('2026-09-15'), equals('15/09/2026'));

      const compRvie = SireComprobanteRvie(
        numRuc: '20600000001',
        nomRazonSocialEmisor: 'MI EMPRESA SAC',
        codTipoCpe: '07',
        numSerie: 'FC01',
        numCpe: '12',
        fecEmision: '2026-09-15',
        codDocIdentidad: '6',
        numDocIdentidad: '20123456789',
        nomRazonSocial: 'CLIENTE TEST SAC',
        mtoBiGravada: 100.0,
        mtoIgv: 18.0,
        mtoIcbper: 0.50,
        mtoTotal: 118.50,
        fecEmisionMod: '2026-09-01',
        codTipoCpeMod: '01',
        numSerieMod: 'F001',
        numCpeMod: '1',
      );
      expect(compRvie.generarCar(), equals('2060000000107FC010000000012'));
      final lineaRvie = compRvie.aTramaRvie();
      final colsRvie = lineaRvie.split('|');
      expect(colsRvie.length, equals(36));
      expect(colsRvie[1], equals('MI EMPRESA SAC'));
      expect(colsRvie[2], equals('202609'));
      expect(colsRvie[4], equals('15/09/2026'));
      expect(colsRvie[12], equals('CLIENTE TEST SAC'));
      expect(colsRvie[23], equals('0.50'));
      expect(colsRvie[28], equals('01/09/2026'));

      const compRce = SireComprobanteRce(
        numRuc: '20600000001',
        nomRazonSocialEmisor: 'MI EMPRESA SAC',
        codTipoCpe: '01',
        numSerie: 'F002',
        numCpe: '45',
        fecEmision: '15/09/2026',
        codDocIdentidad: '6',
        numDocIdentidad: '20999999999',
        nomRazonSocial: 'PROVEEDOR SAC',
        mtoBiGravada: 100.0,
        mtoIgv: 18.0,
        mtoBiGravadaDgng: 50.0,
        mtoIgvDgng: 9.0,
        mtoTotal: 177.0,
        numDetraccion: '12345678',
      );
      final tramaRce = SireGeneradorTrama.generarTramaRce([compRce]);
      final colsRce = tramaRce.split('|');
      expect(colsRce.length, equals(41));
      expect(colsRce[1], equals('MI EMPRESA SAC'));
      expect(colsRce[2], equals('202609'));
      expect(colsRce[13], equals('PROVEEDOR SAC'));
      expect(colsRce[16], equals('50.00'));
      expect(colsRce[34], equals('12345678'));

      const compNoDom = SireComprobanteNoDomiciliado(
        numRuc: '20600000001',
        codTipoCpe: '91',
        numSerie: 'ND01',
        numCpe: '7',
        fecEmision: '2026-09-20',
        nomRazonSocial: 'CLOUD VENDOR INC',
        mtoTotal: 500.0,
        paisResidencia: '9249',
        nifNoDomiciliado: 'US-998877',
        mtoRentaBruta: 500.0,
        mtoRentaNeta: 500.0,
        tasaRetencion: 30.0,
        mtoImpuestoRetenido: 150.0,
      );
      final tramaNoDom =
          SireGeneradorTrama.generarTramaRceNoDomiciliados([compNoDom]);
      final colsNoDom = tramaNoDom.split('|');
      expect(colsNoDom.length, equals(36));
      expect(colsNoDom[0], equals('202609'));
      expect(colsNoDom[16], equals('9249'));
      expect(colsNoDom[19], equals('US-998877'));
    });

    test('Compresión y extracción ZIP con nombre de 33 caracteres', () {
      const comprobante = SireComprobante(
        numCar: '2060000000101F001000000011',
        numRuc: '20600000001',
        nomRazonSocialEmisor: 'EMISOR SAC',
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
      final bytesZip = SireEmpaquetadorZip.comprimirTexto(
        contenidoTexto: trama,
        nombreArchivoTxt: 'LE2060000000120260900140400021112.txt',
      );
      expect(bytesZip, isNotEmpty);
      expect(SireEmpaquetadorZip.extraerPrimerTxt(bytesZip), equals(trama));
    });
  });

  group('Transporte HTTP, TUS 1.0.0, Retry 401 y Certificados Opcionales', () {
    test('Flujo OAuth 2.0, tokenType Bearer y paginación page/perPage', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          return http.Response(
            jsonEncode({
              'access_token': 'token-v2',
              'expires_in': 3600,
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/libros/rvie/propuesta/web/propuesta/202609/comprobantes')) {
          expect(request.url.queryParameters['page'], equals('2'));
          expect(request.url.queryParameters['perPage'], equals('50'));
          return http.Response(jsonEncode({'registros': []}), 200);
        }
        return http.Response('Not found', 404);
      });

      final cliente = SireCliente.produccion(
        credenciales: credenciales,
        clienteHttp: mockClient,
      );

      final token = await cliente.autenticacion.obtenerToken();
      expect(token.encabezadoAutorizacion, equals('Bearer token-v2'));

      final res = await cliente.rvie.consultarPropuesta(
        periodoTributario: '202609',
        paginacion: const SirePaginacion(numPagina: 2, numRegPorPagina: 50),
      );
      expect(res.esExitosa, isTrue);
      cliente.cerrar();
    });

    test('Reintento único automático ante HTTP 401 y protección de headers', () async {
      var conteoTokens = 0;
      var intentosEndpoint = 0;
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          conteoTokens++;
          return http.Response(
            jsonEncode({
              'access_token': 'token-$conteoTokens',
              'token_type': 'Bearer',
              'expires_in': 3600,
            }),
            200,
          );
        }
        intentosEndpoint++;
        if (intentosEndpoint == 1) {
          expect(request.headers['Authorization'], equals('Bearer token-1'));
          return http.Response('Unauthorized', 401);
        }
        expect(request.headers['Authorization'], equals('Bearer token-2'));
        return http.Response(jsonEncode({'registros': []}), 200);
      });

      final cliente = SireCliente(
        configuracion: const SireConfiguracion(
          credenciales: credenciales,
          entorno: SireEntorno.produccion,
          encabezadosPersonalizados: {
            'Authorization': 'DebeSerSobrescrito',
            'X-Custom': 'si',
          },
        ),
        clienteHttp: mockClient,
      );

      final res = await cliente.rvie.consultarPropuesta(periodoTributario: '202609');
      expect(res.esExitosa, isTrue);
      expect(conteoTokens, equals(2));
      expect(intentosEndpoint, equals(2));
    });

    test('Carga resumible TUS 1.0.0 multi-bloque con Upload-Metadata Base64', () async {
      final metodos = <String>[];
      final offsets = <String>[];
      String? metadataHeader;

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          return http.Response(
            jsonEncode({'access_token': 'tus-token', 'expires_in': 3600}),
            200,
          );
        }
        metodos.add(request.method);
        if (request.method == 'POST' &&
            request.url.path
                .endsWith('/libros/rvierce/receptorpropuesta/web/propuesta/upload')) {
          expect(request.headers['Tus-Resumable'], equals('1.0.0'));
          metadataHeader = request.headers['Upload-Metadata'];
          return http.Response(
            '',
            201,
            headers: {
              'location':
                  '/v1/contribuyente/migeigv/libros/rvierce/receptorpropuesta/web/propuesta/upload/abc123',
            },
          );
        }
        if (request.method == 'PATCH' && request.url.path.endsWith('/upload/abc123')) {
          expect(request.headers['Tus-Resumable'], equals('1.0.0'));
          expect(request.headers['Content-Type'],
              equals('application/offset+octet-stream'));
          final offsetActual = int.parse(request.headers['Upload-Offset']!);
          offsets.add(offsetActual.toString());
          final nuevoOffset = offsetActual + request.bodyBytes.length;
          if (nuevoOffset >= 10) {
            return http.Response(
              jsonEncode({'numTicket': '202609000000555', 'codEstado': '01'}),
              200,
              headers: {'upload-offset': '$nuevoOffset'},
            );
          }
          return http.Response(
            '',
            204,
            headers: {'upload-offset': '$nuevoOffset'},
          );
        }
        return http.Response('Not found', 404);
      });

      final cliente = SireCliente.produccion(
        credenciales: credenciales,
        clienteHttp: mockClient,
      );

      final respuesta = await cliente.clienteHttp.subirArchivoTus(
        ruta: '/libros/rvierce/receptorpropuesta/web/propuesta/upload',
        bytesArchivo: List<int>.generate(10, (i) => i),
        metadatos: {
          'filename': 'archivo.zip',
          'codLibro': '140000',
        },
        tamanoBloqueBytes: 4,
      );

      expect(respuesta.statusCode, equals(200));
      expect(metodos, equals(['POST', 'PATCH', 'PATCH', 'PATCH']));
      expect(offsets, equals(['0', '4', '8']));
      expect(
        metadataHeader,
        contains('filename ${base64Encode(utf8.encode('archivo.zip'))}'),
      );
      expect(
        metadataHeader,
        contains('codLibro ${base64Encode(utf8.encode('140000'))}'),
      );
    });

    test('Certificado opcional en Producción y rechazo explícito de Mock', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          return http.Response(
            jsonEncode({'access_token': 'ok', 'expires_in': 3600}),
            200,
          );
        }
        return http.Response(
          jsonEncode({'numTicket': '202609000000111', 'codEstado': '01'}),
          200,
        );
      });

      final clienteProd = SireCliente.produccion(
        credenciales: credenciales,
        clienteHttp: mockClient,
      );

      // Sin certificado en Producción debe permitirse (SIRE REST usa OAuth2)
      final resSinCert = await clienteProd.rvie.aceptarPropuesta(
        periodoTributario: '202609',
        certificado: null,
      );
      expect(resSinCert.esExitosa, isTrue);

      // Si se pasa mockPruebas() explícitamente en Producción debe lanzar SireExcepcionCertificado
      expect(
        () => clienteProd.rvie.aceptarPropuesta(
          periodoTributario: '202609',
          certificado: SireCertificadoDigital.mockPruebas(),
        ),
        throwsA(isA<SireExcepcionCertificado>()),
      );
    });

    test('Validación de periodoTributario y decodificación JSON segura', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          return http.Response(
            jsonEncode({'access_token': 'ok', 'expires_in': 3600}),
            200,
          );
        }
        return http.Response('<html>Mantenimiento SUNAT</html>', 200);
      });

      final cliente = SireCliente.pruebas(
        credenciales: credenciales,
        clienteHttp: mockClient,
      );

      expect(
        () => cliente.rvie.consultarPropuesta(periodoTributario: '2026-09'),
        throwsArgumentError,
      );

      final resHtml = await cliente.rvie.consultarPropuesta(
        periodoTributario: '202609',
      );
      expect(resHtml.esExitosa, isFalse);
      expect(resHtml.codigoEstadoHttp, equals(200));
    });
  });

  group('Servicios RVIE, RCE, Padrón y Tickets (Contratos SUNAT)', () {
    test('Padrón consultarPeriodos y Tickets consultaestadotickets / archivoreporte / backoff', () async {
      var consultaTicketCount = 0;
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          return http.Response(
            jsonEncode({'access_token': 'tok', 'expires_in': 3600}),
            200,
          );
        }
        if (request.url.path.endsWith('/libros/rvierce/padron/web/omisos/140000/periodos')) {
          return http.Response(
            jsonEncode([
              {
                'numEjercicio': '2026',
                'desEstado': 'Abierto',
                'lisPeriodos': [
                  {
                    'perTributario': '202609',
                    'codEstado': '01',
                    'desEstado': 'Pendiente',
                  }
                ]
              }
            ]),
            200,
          );
        }
        if (request.url.path.endsWith(
            '/libros/rvierce/gestionprocesosmasivos/web/masivo/consultaestadotickets')) {
          expect(request.url.queryParameters['numTicket'], equals('T-100'));
          expect(request.url.queryParameters['perIni'], equals('202609'));
          consultaTicketCount++;
          final estado = consultaTicketCount == 1 ? '03' : '06';
          return http.Response(
            jsonEncode({
              'registros': [
                {
                  'numTicket': 'T-100',
                  'codEstadoProceso': estado,
                  'archivoReporte': [
                    {
                      'nomArchivoReporte': 'LE2060000000120260900140400021112.zip',
                      'codTipoArchivoReporte': '01',
                    }
                  ]
                }
              ]
            }),
            200,
          );
        }
        if (request.url.path.endsWith(
            '/libros/rvierce/gestionprocesosmasivos/web/masivo/archivoreporte')) {
          expect(request.url.queryParameters['nomArchivoReporte'],
              equals('LE2060000000120260900140400021112.zip'));
          expect(request.url.queryParameters['codTipoArchivoReporte'], equals('01'));
          return http.Response.bytes([1, 2, 3, 4], 200);
        }
        return http.Response('Not found', 404);
      });

      final cliente = SireCliente.produccion(
        credenciales: credenciales,
        clienteHttp: mockClient,
      );

      final resPeriodos = await cliente.padron.consultarPeriodos(codLibro: '140000');
      expect(resPeriodos.esExitosa, isTrue);
      expect(resPeriodos.datos?.first.numEjercicio, equals('2026'));
      expect(resPeriodos.datos?.first.periodos.first.perTributario, equals('202609'));

      final resTicket = await cliente.tickets.esperarTicket(
        numTicket: 'T-100',
        perIni: '202609',
        perFin: '202609',
        intervalo: const Duration(milliseconds: 5),
      );
      expect(resTicket.esExitosa, isTrue);
      expect(resTicket.datos?.estado, equals(SireEstadoTicket.terminado));
      expect(resTicket.datos?.esExitoso, isTrue);
      expect(resTicket.datos?.estaTerminado, isTrue);

      final resDescarga = await cliente.tickets.descargarArchivoReporte(
        numTicket: 'T-100',
        nomArchivoReporte: resTicket.datos!.nomArchivoReporte!,
      );
      expect(resDescarga.esExitosa, isTrue);
      expect(resDescarga.datos, equals([1, 2, 3, 4]));
    });

    test('RVIE y RCE contratos completos (TUS, exportacioncomprobantepropuesta, resumen, inconsistencias, constancias, no domiciliados)', () async {
      final rutasLlamadas = <String>[];

      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          return http.Response(
            jsonEncode({'access_token': 'tok-all', 'expires_in': 3600}),
            200,
          );
        }
        rutasLlamadas.add('${request.method} ${request.url.path}');

        if (request.url.path.endsWith('/receptorpropuesta/web/propuesta/upload') &&
            request.method == 'POST') {
          return http.Response(
            '',
            201,
            headers: {'location': '${request.url.path}/tus-id'},
          );
        }
        if (request.url.path.endsWith('/tus-id') && request.method == 'PATCH') {
          return http.Response(
            jsonEncode({'numTicket': 'T-TUS', 'codEstado': '01'}),
            200,
          );
        }
        if (request.url.path.endsWith('/exportacioncomprobantepropuesta')) {
          expect(request.url.queryParameters['codTipoArchivo'], equals('0'));
          expect(request.url.queryParameters['codOrigenEnvio'], equals('2'));
          return http.Response(jsonEncode({'numTicket': 'T-EXP', 'codEstado': '01'}), 200);
        }
        if (request.url.path.endsWith('/aceptapropuesta') ||
            request.url.path.endsWith('/aceptarpropuesta')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['codOrigenEnvio'], equals('2'));
          return http.Response(jsonEncode({'numTicket': 'T-ACP', 'codEstado': '01'}), 200);
        }
        if (request.url.path.endsWith('/incluirexcluir') ||
            request.url.path.endsWith('/preliminar')) {
          return http.Response(jsonEncode({'numTicket': 'T-OP', 'codEstado': '01'}), 200);
        }
        if (request.url.path.contains('/resumencomprobantes/202609/1/0/exporta')) {
          return http.Response(
            jsonEncode({'totalComprobantes': 5, 'mtoTotalImporte': 590.0}),
            200,
          );
        }
        if (request.url.path.endsWith('/inconsistencias/202609/consulta')) {
          return http.Response(
            jsonEncode({
              'registros': [
                {
                  'numCar': 'CAR-1',
                  'codInconsistencia': 'E01',
                  'desInconsistencia': 'Diferencia de IGV',
                }
              ]
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/constancias/202609/descarga')) {
          return http.Response.bytes([37, 80, 68, 70], 200);
        }
        return http.Response('Not found: ${request.url.path}', 404);
      });

      final cliente = SireCliente.produccion(
        credenciales: credenciales,
        clienteHttp: mockClient,
      );

      // RVIE
      expect((await cliente.rvie.aceptarPropuesta(periodoTributario: '202609')).esExitosa, isTrue);
      expect((await cliente.rvie.reemplazarPropuesta(periodoTributario: '202609', comprobantes: [])).esExitosa, isTrue);
      expect((await cliente.rvie.complementarPropuesta(periodoTributario: '202609', comprobantes: [])).esExitosa, isTrue);
      expect((await cliente.rvie.incluirExcluirComprobantes(periodoTributario: '202609', numCars: ['C1'], incluir: true)).esExitosa, isTrue);
      expect((await cliente.rvie.eliminarPreliminar(periodoTributario: '202609')).esExitosa, isTrue);
      expect((await cliente.rvie.registrarAjustesPosteriores(periodoTributario: '202609', comprobantes: [], correlativoAjuste: '01')).esExitosa, isTrue);
      expect((await cliente.rvie.consultarResumenPropuesta(periodoTributario: '202609')).datos?.totalComprobantes, equals(5));
      expect((await cliente.rvie.consultarInconsistencias(periodoTributario: '202609')).datos?.first.codInconsistencia, equals('E01'));
      expect((await cliente.rvie.descargarConstancia(periodoTributario: '202609')).datos?.bytesPdf, equals([37, 80, 68, 70]));

      // RCE
      expect((await cliente.rce.descargarPropuestaCompras(periodoTributario: '202609')).esExitosa, isTrue);
      expect((await cliente.rce.aceptarPropuestaCompras(periodoTributario: '202609')).esExitosa, isTrue);
      expect((await cliente.rce.reemplazarPropuestaCompras(periodoTributario: '202609', comprobantes: [])).esExitosa, isTrue);
      expect((await cliente.rce.cargarNoDomiciliados(periodoTributario: '202609', comprobantes: [])).esExitosa, isTrue);
      expect((await cliente.rce.complementarPropuestaCompras(periodoTributario: '202609', comprobantes: [])).esExitosa, isTrue);
      expect((await cliente.rce.incluirExcluirComprobantesCompras(periodoTributario: '202609', numCars: ['C2'], incluir: false)).esExitosa, isTrue);
      expect((await cliente.rce.eliminarPreliminarCompras(periodoTributario: '202609')).esExitosa, isTrue);
      expect((await cliente.rce.registrarAjustesPosterioresCompras(periodoTributario: '202609', comprobantes: [], correlativoAjuste: '01')).esExitosa, isTrue);
      expect((await cliente.rce.consultarResumenPropuesta(periodoTributario: '202609')).datos?.totalImporte, equals(590.0));
      expect((await cliente.rce.consultarInconsistenciasCompras(periodoTributario: '202609')).datos?.length, equals(1));
      expect((await cliente.rce.descargarConstanciaCompras(periodoTributario: '202609')).datos?.codLibro, equals('080000'));

      expect(rutasLlamadas.any((r) => r.startsWith('DELETE ')), isTrue);
    });
  });

  group('Endurecimiento de Seguridad y SireExcepcionHttp', () {
    test('SireCredenciales.toString redacta secretos y sonValidas rechaza signos', () {
      const credSigno = SireCredenciales(
        ruc: '+1234567890',
        usuarioSol: 'USER',
        claveSol: 'mi-clave-sol-secreta',
        clientId: 'cid',
        clientSecret: 'mi-client-secret-top',
      );
      expect(credSigno.sonValidas, isFalse);

      final texto = credenciales.toString();
      expect(texto, isNot(contains(credenciales.claveSol)));
      expect(texto, isNot(contains(credenciales.clientSecret)));
      expect(texto, contains('***'));
    });

    test('sanitizarMensajeRespuesta redacta tokens/secretos y trunca cuerpos largos', () {
      final largo = 'Bearer secreto123 {"access_token":"abc","client_secret":"xyz"} ${'A' * 300}';
      final limpio = SireClienteHttp.sanitizarMensajeRespuesta(largo, maxLongitud: 80);
      expect(limpio, isNot(contains('secreto123')));
      expect(limpio, isNot(contains('"abc"')));
      expect(limpio, isNot(contains('"xyz"')));
      expect(limpio, contains('[REDACTED]'));
      expect(limpio.length, equals(83));
    });

    test('Fallo de red en SireClienteHttp lanza SireExcepcionHttp sanitizada', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/oauth2/token')) {
          return http.Response(
            jsonEncode({'access_token': 'tok-net', 'expires_in': 3600}),
            200,
          );
        }
        throw http.ClientException('Connection reset Bearer leakedToken');
      });

      final cliente = SireCliente.produccion(
        credenciales: credenciales,
        clienteHttp: mockClient,
      );

      await expectLater(
        () => cliente.rvie.consultarPropuesta(periodoTributario: '202609'),
        throwsA(
          isA<SireExcepcionHttp>().having(
            (e) => e.mensaje,
            'mensaje',
            allOf(contains('[REDACTED]'), isNot(contains('leakedToken'))),
          ),
        ),
      );
    });
  });
}
