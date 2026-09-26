# sunat_sire_dart

[![Pub Version](https://img.shields.io/pub/v/sunat_sire_dart)](https://pub.dev/packages/sunat_sire_dart)
[![Dart SDK](https://img.shields.io/badge/Dart-3.13+-blue.svg)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Librería Dart para interactuar con la API del **Sistema Integrado de Registros Electrónicos (SIRE)** de la SUNAT (Perú), facilitando la gestión del **RVIE** (Registro de Ventas e Ingresos Electrónico) y **RCE** (Registro de Compras Electrónico).

---

## Características

- Autenticación OAuth 2.0 con credenciales SUNAT (RUC, Usuario SOL, Clave SOL, Client ID y Client Secret).
- Consulta y descarga de propuestas de ventas (RVIE) y compras (RCE).
- Aceptación, reemplazo e inclusión de comprobantes en las propuestas.
- Monitoreo de tickets asíncronos y descarga de reportes zip/txt.
- Modelos tipados y validaciones acordes a la normativa tributaria vigente.

---

## Instalación

Agrega la dependencia a tu archivo `pubspec.yaml`:

```yaml
dependencies:
  sunat_sire_dart: ^0.1.0
```

Luego ejecuta:

```bash
dart pub get
```

---

## Uso básico

```dart
import 'package:sunat_sire_dart/sunat_sire_dart.dart';

void main() {
  // Inicialización del cliente SIRE
  print('Cliente sunat_sire_dart listo para integración');
}
```

---

## Documentación y Ejemplos

- Para ver un ejemplo ejecutable, revisa [`example/sunat_sire_dart_example.dart`](example/sunat_sire_dart_example.dart).
- Para detalles de arquitectura y especificación de endpoints, revisa el [Manual Técnico](doc/MANUAL_TECNICO.md).

---

## Licencia

Este proyecto está bajo la Licencia MIT. Consulta el archivo [LICENSE](LICENSE) para más detalles.

**Autor:** César A Vergara Buenaventura (<cesarvergarab@gmail.com>)
