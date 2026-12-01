# Technology Stack

## Core Sections (Required)

### 1) Runtime Summary

| Area | Value | Evidence |
|------|-------|----------|
| Primary language | Dart | `pubspec.yaml` |
| Runtime + version | Dart SDK `^3.11.1` (README references `3.13+`) | `pubspec.yaml`, `README.md` |
| Package manager | `dart pub` | `pubspec.yaml`, `pubspec.lock` |
| Module/build system | Standard Dart package layout (`lib/`, `lib/src/`, `test/`, `example/`) | `pubspec.yaml`, `lib/sunat_sire_dart.dart` |

### 2) Production Frameworks and Dependencies

| Dependency | Version | Role in system | Evidence |
|------------|---------|----------------|----------|
| `http` | `^1.6.0` | HTTP/REST transport (`GET`, JSON `POST`, `MultipartRequest`) for SUNAT OAuth2 and SIRE endpoints | `pubspec.yaml`, `lib/src/comunicacion/sire_cliente_http.dart`, `lib/src/autenticacion/sire_servicio_autenticacion.dart` |
| `archive` | `^4.3.0` (locked `4.5.2`) | In-memory ZIP compression and `.txt` extraction for SIRE flat-file payloads | `pubspec.yaml`, `pubspec.lock`, `lib/src/generador/sire_empaquetador_zip.dart` |
| `sunat_cpe_dart` | `^0.1.0` | Interoperability adapter for X.509/PKCS#12 digital certificate models (`CPE_CertificadoDigital`) | `pubspec.yaml`, `lib/src/seguridad/sire_certificado_digital.dart` |

### 3) Development Toolchain

| Tool | Purpose | Evidence |
|------|---------|----------|
| `lints` (`^6.0.0`) | Static analysis rules (`package:lints/recommended.yaml`) via `dart analyze` | `pubspec.yaml`, `analysis_options.yaml` |
| `test` (`^1.25.6`) | Unit test runner and assertions (`dart test`), paired with `package:http/testing.dart` (`MockClient`) | `pubspec.yaml`, `test/sunat_sire_dart_test.dart` |

### 4) Key Commands

```bash
dart pub get
dart analyze
dart test
dart run example/sunat_sire_dart_example.dart
dart pub publish --dry-run
```

### 5) Environment and Config

- Config sources: Programmatic Dart objects (`SireCredenciales`, `SireEntorno`, `SireConfiguracion`) passed at runtime; no `.env` files or `Platform.environment` reads exist in the codebase.
- Required env vars: None read directly by library code (`[TODO]` if host applications inject SOL/API credentials via environment variables).
- Deployment/runtime constraints: Pure Dart library (`sdk: ^3.11.1`) without `dart:io` `HttpClient` or native FFI bindings; direct browser usage against SUNAT endpoints is subject to server-side CORS restrictions on SUNAT's API gateway.

### 6) Evidence

- `pubspec.yaml`
- `pubspec.lock`
- `analysis_options.yaml`
- `lib/src/comunicacion/sire_cliente_http.dart`
- `lib/src/seguridad/sire_certificado_digital.dart`
- `lib/src/generador/sire_empaquetador_zip.dart`
