# sunat_sire_dart

[![Pub Version](https://img.shields.io/pub/v/sunat_sire_dart)](https://pub.dev/packages/sunat_sire_dart)
[![Dart SDK](https://img.shields.io/badge/Dart-3.11+-blue.svg)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Librería Dart pura para interactuar con la API REST del **Sistema Integrado de Registros Electrónicos (SIRE)** de la SUNAT (Perú), cubriendo el **RVIE** (Registro de Ventas e Ingresos Electrónico) y el **RCE** (Registro de Compras Electrónico y No Domiciliados).

---

## Características

- Autenticación OAuth 2.0 (`Bearer`) con credenciales SOL y renovación automática ante HTTP `401`.
- Consulta del padrón de periodos habilitados (`SirePadronServicio`).
- Gestión completa RVIE y RCE: propuestas, exportación, aceptación, reemplazo y complemento vía **TUS 1.0.0**, inclusión/exclusión por CAR, preliminares, ajustes posteriores (`CC=03`), inconsistencias y constancias.
- Soporte para RCE de sujetos no domiciliados (`080500` - Anexo 9).
- Generación de tramas delimitadas por plecas (`|`), nomenclatura oficial de 33 caracteres (R.S. N° 112-2021/SUNAT) y empaquetado ZIP en memoria.
- Monitoreo de tickets asíncronos (`00`..`06`) con backoff exponencial y descarga de reportes.
- URLs base personalizables para simuladores locales (`urlBaseSirePersonalizada`, `urlSeguridadPersonalizada`).

---

## Instalación

Agrega la dependencia a tu archivo `pubspec.yaml`:

```yaml
dependencies:
  sunat_sire_dart: ^0.2.0
```

Luego ejecuta:

```bash
dart pub get
```

---

## Uso básico

```dart
import 'package:sunat_sire_dart/sunat_sire_dart.dart';

Future<void> main() async {
  const credenciales = SireCredenciales(
    ruc: '20600000001',
    usuarioSol: 'MODDATOS',
    claveSol: 'moddatos',
    clientId: 'tu-client-id',
    clientSecret: 'tu-client-secret',
  );

  final cliente = SireCliente.produccion(credenciales: credenciales);
  try {
    final periodos = await cliente.padron.consultarPeriodos(codLibro: '140000');
    if (periodos.esExitosa) {
      final propuesta = await cliente.rvie.consultarPropuesta(
        periodoTributario: '202609',
      );
      print('Comprobantes en propuesta: ${propuesta.datos?.length ?? 0}');
    }
  } finally {
    cliente.cerrar();
  }
}
```

---

## Documentación y Ejemplos

- Revisa [`example/sunat_sire_dart_example.dart`](example/sunat_sire_dart_example.dart) para generación de tramas y nomenclatura.
- Consulta el [Manual Técnico](doc/MANUAL_TECNICO.md) y `docs/codebase/` para arquitectura y contratos SUNAT.

---

## Licencia

Este proyecto está bajo la Licencia MIT. Consulta el archivo [LICENSE](LICENSE) para más detalles.

**Autor:** César A Vergara Buenaventura (<cesarvergarab@gmail.com>)
