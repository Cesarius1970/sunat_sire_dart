# Manual Técnico: sunat_sire_dart

## 1. Visión General
Librería en Dart diseñada para la integración con la API del **Sistema Integrado de Registros Electrónicos (SIRE)** de la SUNAT (Superintendencia Nacional de Aduanas y de Administración Tributaria del Perú).
El sistema SIRE abarca dos componentes principales:
- **RVIE**: Registro de Ventas e Ingresos Electrónico.
- **RCE**: Registro de Compras Electrónico.

---

## 2. Estructura de Directorios del Proyecto

```
sunat_sire_dart/
├── doc/
│   ├── HISTORICO_PROMPTS.md  # Registro secuencial de prompts y respuestas
│   └── MANUAL_TECNICO.md     # Este manual técnico
├── lib/
│   ├── sunat_sire_dart.dart  # Punto de entrada y exportaciones públicas
│   └── src/
│       └── sunat_sire_dart_base.dart # Implementación base e interfaces internas
├── test/
│   └── sunat_sire_dart_test.dart # Pruebas unitarias
├── example/
│   └── sunat_sire_dart_example.dart # Ejemplos de uso
├── AGENTS.md                 # Reglas del proyecto para agentes
├── GEMINI.md                 # Enlace/copia de reglas para asistentes AI
├── AUTHORS                   # Autoría oficial del proyecto
├── LICENSE                   # Licencia MIT con copyright de César A Vergara Buenaventura
├── CHANGELOG.md              # Registro de versiones y cambios del paquete
├── README.md                 # Documentación principal para pub.dev
├── analysis_options.yaml     # Reglas de linter Dart
└── pubspec.yaml              # Dependencias y metadata del paquete Dart
```


---

## 3. Componentes y Módulos

### 3.1 `lib/sunat_sire_dart.dart`
- **Propósito:** Biblioteca raíz (`library`) del paquete.
- **Responsabilidad:** Exportar todas las clases, modelos, excepciones y clientes públicos accesibles para los consumidores del paquete.
- **Exportaciones actuales:**
  - `src/sunat_sire_dart_base.dart`

### 3.2 `lib/src/sunat_sire_dart_base.dart`
- **Propósito:** Núcleo de lógica y tipos base.
- **Componentes actuales:**
  - `SireBase`: Clase base inicial para componentes y clientes del SIRE SUNAT.
  - Indicador de estado `estaActivo`.

---

## 4. Convenciones de Idioma y Nomenclatura

- **Idioma:** Español en nombres de clases, métodos, variables, comentarios y documentación interna.
- **Prefijo Sire / SIRE:**
  - Clases y enums: Prefijo `Sire` en UpperCamelCase (ej. `SireBase`, `SireCliente`, `SireAutenticacion`, `SireTicket`).
  - Constantes: `SIRE` donde corresponda según reglas de estilo Dart.
  - Variables y métodos: Prefijo `sire` o integración natural en lowerCamelCase (ej. `sireCliente`, `sireBase`).
  - **Excepción SUNAT API:** Los campos y parámetros que mapean directamente los contratos JSON de SUNAT conservan sus nombres originales exactos (ej. `numTicket`, `codEstado`, `fecInicio`) para garantizar la serialización.

---

## 5. Guía de Arquitectura Prevista para SIRE SUNAT


La arquitectura seguirá los siguientes módulos especializados:

1. **Autenticación (Auth)**:
   - Gestión de tokens OAuth 2.0 (Client ID / Client Secret + RUC/Usuario SOL/Clave SOL).
   - Renovación automática y almacenamiento seguro de token de sesión.

2. **RVIE (Registro de Ventas e Ingresos Electrónico)**:
   - Descarga de propuestas RVIE (tickets, consultas masivas, archivos zip/txt).
   - Aceptación, reemplazo o complementación de propuesta de ventas.
   - Generación de preliminares y libros electrónicos.

3. **RCE (Registro de Compras Electrónico)**:
   - Consulta de propuesta de compras RCE y compras no domiciliadas.
   - Reemplazo y ajuste de comprobantes de compras.
   - Cierre y generación de registros.

4. **Gestión de Consultas y Descargas Asíncronas (Tickets)**:
   - Envío de solicitudes asíncronas con recepción de `numTicket`.
   - Polling de estado de ticket (`procesando`, `terminado`, `error`).
   - Descarga y descompresión de archivos generados por SUNAT.

5. **Modelos de Datos y Mapeo**:
   - Modelos inmutables tipados para comprobantes, estructuras de archivos planos y respuestas JSON.
   - Serialización y deserialización segura con validaciones específicas de reglas tributarias SUNAT.

---

## 6. Mantenimiento y Actualizaciones

- Cada nuevo archivo, clase, algoritmo o refactorización debe documentarse en este manual.
- Las funciones deben contar con documentación interna DartDoc (`///`) siguiendo las directrices de Effective Dart.

---

## 7. Licencia, Autoría y Publicación en pub.dev

- **Autor:** César A Vergara Buenaventura (`cesarvergarab@gmail.com`).
- **Licencia:** MIT (archivo `LICENSE`).
- **Verificación pub.dev:**
  - `pubspec.yaml` incluye `description` (longitud óptima 60-180 caracteres), `repository`, `issue_tracker`, `homepage`, `topics` y `environment`.
  - `CHANGELOG.md` documenta la versión `0.1.0`.
  - `README.md` estructurado según directrices oficiales de pub.dev con ejemplos y badges.
  - Validación con `dart pub publish --dry-run` requerida antes de cada release.


