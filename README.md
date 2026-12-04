<div align="center">
  <img src="assets/icon/Logo.png" alt="Logo de LUMINA" width="140">

  # LUMINA

  **Conoce tu consumo eléctrico. Administra tus dispositivos. Toma mejores decisiones.**

  ![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
  ![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
  ![Firebase](https://img.shields.io/badge/Firebase-DD2C00?style=flat-square&logo=firebase&logoColor=white)
  ![Versión](https://img.shields.io/badge/versión-1.0.0-4891E7?style=flat-square)

  [Descripción](#descripción) · [Funcionalidades](#funcionalidades) · [Capturas](#capturas-de-pantalla) · [Tecnologías](#tecnologías-utilizadas) · [Instalación](#instalación-y-ejecución) · [Equipo](#autores-y-colaboradores)
</div>

---

## Descripción

**LUMINA** es una aplicación desarrollada con Flutter que permite registrar, calcular y visualizar el consumo eléctrico estimado de los aparatos de un hogar. A partir de la potencia de cada dispositivo, las horas de uso diario y los días de utilización, la aplicación calcula el consumo en kilowatt-hora (kWh) y estima su costo económico.

El proyecto integra Firebase para la autenticación y el almacenamiento de información en la nube, de manera que cada usuario pueda consultar sus registros y preferencias desde su cuenta.

## Objetivo

Facilitar el control del consumo de energía eléctrica mediante una herramienta intuitiva que permita identificar los dispositivos que más consumen, consultar el gasto estimado y establecer límites mensuales para fomentar un uso responsable de la energía.

## Funcionalidades

| Módulo | Descripción |
| --- | --- |
| **Inicio** | Resumen del mes actual con el consumo acumulado, costo estimado, cantidad de aparatos registrados y gráficas de barras. |
| **Consumos** | Registro de aparatos indicando su nombre, potencia en watts, horas de uso diario y días de uso; cálculo automático de kWh y gasto. Incluye gráficas por consumo o costo y ordenamiento de registros. |
| **Dispositivos** | Consulta, edición y eliminación de aparatos registrados, con filtros para el mes actual o todo el historial. |
| **Autenticación** | Registro e inicio de sesión mediante correo y contraseña o cuenta de Google. |
| **Perfil** | Personalización del apodo y de la fotografía de perfil desde la galería. |
| **Alertas** | Configuración de límites mensuales de consumo y gasto. Se muestran avisos dentro de la aplicación cuando se supera un límite activo. |
| **Seguridad y privacidad** | Cambio de contraseña, vinculación de cuenta de Google y opción de difuminar la interfaz al minimizar la aplicación. |
| **Ajustes** | Selección de moneda, tema claro, oscuro o del sistema, preferencia de red (guardada como ajuste) y eliminación de los registros del mes actual o de todo el historial. |

Lista de funciones
Las siguientes funciones describen las acciones disponibles para el usuario dentro de LUMINA.

Acceso y cuenta de usuario
- Crear una cuenta con nombre, correo electrónico y contraseña.
- Iniciar sesión con correo electrónico y contraseña o con una cuenta de Google.
- Cambiar la contraseña de la cuenta.
- Vincular una cuenta de Google.
- Personalizar el apodo y la fotografía del perfil.
Registro y cálculo del consumo
- Registrar aparatos eléctricos con su nombre, potencia en watts, horas de uso diario y días de uso al mes.
- Calcular automáticamente el consumo estimado de cada aparato en kWh.
- Estimar el costo económico de la energía consumida.
- Guardar los registros de consumo en Cloud Firestore.
Dashboard y visualización
- Consultar el consumo acumulado y el gasto estimado del mes actual.
- Visualizar la cantidad de aparatos registrados.
- Consultar gráficas de barras por consumo eléctrico o costo estimado.
- Ordenar los registros para facilitar la comparación entre aparatos.
Administración de dispositivos
- Visualizar el listado de aparatos registrados.
- Editar los datos de un aparato.
- Eliminar aparatos del listado.
- Filtrar los dispositivos del mes actual o consultar todo el historial.
Notificaciones y alertas
- Activar o desactivar los avisos de consumo.
- Establecer límites mensuales de consumo (kWh) y de gasto estimado.
- Mostrar avisos dentro de la aplicación cuando se supera un límite activo.
- Modificar o eliminar los límites establecidos.
Configuración y privacidad
- Seleccionar la moneda en la que se muestran los costos estimados.
- Cambiar entre el tema claro, oscuro o del sistema.
- Guardar la preferencia de red del usuario.
- Activar la opción de difuminar la interfaz al minimizar la aplicación.
- Borrar los registros del mes actual o todo el historial de consumos.

## Capturas de pantalla

Capturas reales de LUMINA en Android, mostrando la autenticación, el resumen mensual, las gráficas y la gestión de dispositivos.

<table align="center">
  <tr>
    <td align="center" valign="top">
      <strong>01 · Inicio</strong><br>
      <img src="screenshots/01-inicio.png" alt="01 · Inicio de LUMINA" width="220"><br>
      <sub>Resumen general del mes actual</sub>
    </td>
    <td align="center" valign="top">
      <strong>02 · Login</strong><br>
      <img src="screenshots/02-login.png" alt="02 · Login de LUMINA" width="220"><br>
      <sub>Acceso con correo o Google</sub>
    </td>
    <td align="center" valign="top">
      <strong>03 · Registro</strong><br>
      <img src="screenshots/03-registro.png" alt="03 · Registro de LUMINA" width="220"><br>
      <sub>Creación de una cuenta</sub>
    </td>
  </tr>
</table>

<table align="center">
  <tr>
    <td align="center" valign="top">
      <strong>04 · Dashboard de consumo</strong><br>
      <img src="screenshots/04-dashboard.png" alt="04 · Dashboard de consumo de LUMINA" width="220"><br>
      <sub>Detalle gráfico y cálculo de consumo</sub>
    </td>
    <td align="center" valign="top">
      <strong>05 · Funcionalidades principales</strong><br>
      <img src="screenshots/05-funcionalidades.png" alt="05 · Funcionalidades principales de LUMINA" width="220"><br>
      <sub>Gestión de dispositivos y gasto estimado</sub>
    </td>
  </tr>
</table>

## Tecnologías utilizadas

| Tecnología | Uso en el proyecto |
| --- | --- |
| **Flutter** | Framework para el desarrollo de la interfaz y la aplicación. |
| **Dart** | Lenguaje de programación utilizado para la lógica, cálculos e interfaz. |
| **Material 3** | Componentes visuales y personalización de temas. |
| **Firebase Core** | Inicialización y conexión con los servicios de Firebase. |
| **Firebase Authentication** | Registro, inicio de sesión y administración de cuentas. |
| **Cloud Firestore** | Base de datos NoSQL para almacenar perfiles, preferencias y registros de consumo por usuario. |
| **Google Sign-In** | Autenticación y vinculación de cuentas de Google. |
| **fl_chart** | Generación de gráficas de barras para visualizar el consumo y el gasto. |
| **image_picker** | Selección de imágenes de perfil desde la galería. |
| **Git y GitHub** | Control de versiones y administración del código fuente. |

El proyecto también declara las dependencias `intl`, `shared_preferences` y `cupertino_icons`, así como herramientas de desarrollo como `flutter_lints`, `flutter_test` y `flutter_launcher_icons`.

## Arquitectura y funcionamiento

LUMINA utiliza un enfoque cliente-nube. La aplicación Flutter ejecuta los cálculos y presenta la información al usuario, mientras que Firebase proporciona la autenticación y la persistencia de datos.

```mermaid
flowchart TD
    U[Usuario] --> A[Aplicación LUMINA - Flutter]
    A --> B[Firebase Authentication]
    A --> C[Calculadora de consumo]
    C --> D[Cloud Firestore]
    A <--> D
    A --> E[Resumen mensual y gráficas]
    A --> F[Alertas de límites]
```

### Cálculo de consumo

El cálculo se realiza mediante la siguiente fórmula:

**Consumo (kWh) = Potencia (W) × Horas de uso diario × Días de uso / 1000**

Por ejemplo, un aparato de 100 W que se utiliza 5 horas al día durante 30 días genera un consumo estimado de:

```text
(100 × 5 × 30) / 1000 = 15 kWh
```

El costo se calcula por registro mediante una tarifa escalonada definida en la clase `CalculadoraConsumo`:

| Tramo de consumo | Importe por kWh (MXN) |
| --- | ---: |
| Primeros 150 kWh | $1.015 |
| Siguientes 130 kWh | $1.239 |
| Excedente de 280 kWh | $3.620 |

Los importes de los registros se suman para mostrar el gasto estimado mensual. La aplicación permite visualizarlos en MXN, USD, EUR, COP, ARS, CLP y BRL mediante factores de conversión fijos.

> **Nota:** LUMINA calcula estimaciones a partir de los datos ingresados por el usuario. No realiza mediciones físicas mediante medidores o sensores, ni consulta tarifas eléctricas o tipos de cambio en tiempo real. El resultado no sustituye el importe de un recibo oficial de electricidad. La preferencia de red es un ajuste guardado en Firestore; no controla por sí misma la conexión del dispositivo.

### Almacenamiento de datos

Cloud Firestore organiza los registros mediante el identificador único (UID) de cada cuenta autenticada:

```text
usuarios/
└── {uid}/
    ├── Datos del perfil
    ├── Preferencias y límites mensuales
    └── consumos/
        └── {idConsumo}/
            ├── dispositivo
            ├── watts
            ├── horasDia
            ├── diasMes
            ├── kwh
            ├── costoEstimado
            └── fecha
```

La interfaz escucha actualizaciones de Firestore para reflejar los cambios en los registros y los resúmenes. Las fotos seleccionadas desde la galería se almacenan en el documento de perfil como texto codificado en Base64.

## Estructura del proyecto

```text
lumina-app/
├── android/                 # Configuración de Android
├── ios/                     # Configuración de iOS
├── lib/
│   ├── main.dart            # Interfaz, autenticación y lógica de la aplicación
│   └── firebase_options.dart # Configuración de Firebase por plataforma
├── assets/
│   └── icon/
│       └── Logo.png         # Logo de LUMINA
├── linux/                   # Archivos de plataforma Linux
├── macos/                   # Archivos de plataforma macOS
├── web/                     # Archivos de plataforma web
├── windows/                 # Archivos de plataforma Windows
├── test/                    # Pruebas del proyecto
├── firebase.json            # Configuración de FlutterFire
├── pubspec.yaml             # Dependencias y versión
├── pubspec.lock             # Versiones resueltas de dependencias
├── analysis_options.yaml    # Configuración de análisis de código
└── README.md                # Documentación del proyecto
```

La mayor parte de la implementación se concentra en `lib/main.dart`, organizada en clases y widgets como `CalculadoraConsumo`, `AuthWrapper`, `PantallaPrincipal`, `TabInicio`, `TabConsumos` y `TabDispositivos`.

## Instalación y ejecución

### Requisitos

- Git.
- Flutter SDK con una versión de Dart compatible con la restricción `^3.13.2` del archivo `pubspec.yaml`.
- Android Studio o un editor como Visual Studio Code con las herramientas de Flutter instaladas.
- Android SDK 36, NDK 28.2.13676358 y Java 17 para la configuración de Android del repositorio.
- Un emulador Android o un dispositivo físico con depuración USB habilitada.
- Conexión a Internet para los servicios de Firebase.

### 1. Clonar el repositorio

```bash
git clone https://github.com/cenni2020/lumina-app.git
cd lumina-app
```

### 2. Verificar el entorno e instalar las dependencias

```bash
flutter doctor
flutter pub get
```

### 3. Configurar Firebase

El repositorio incluye archivos de configuración de Firebase. Si se desea utilizar un proyecto de Firebase propio:

1. Crear un proyecto en [Firebase Console](https://console.firebase.google.com/).
2. Habilitar los métodos de autenticación **Correo electrónico/contraseña** y **Google**.
3. Crear una base de datos de Cloud Firestore y configurar reglas de seguridad que permitan a cada usuario autenticado acceder únicamente a sus propios documentos y subcolecciones. El repositorio no incluye reglas de Firestore para desplegar.
4. Registrar la aplicación Android con su identificador de paquete y configurar las huellas SHA requeridas por Google Sign-In. Se pueden consultar con la tarea `signingReport` de Gradle en Android Studio, una vez que el proyecto tenga disponible el Gradle Wrapper. Los scripts del Wrapper no están incluidos en el repositorio; si hacen falta, recuperar la configuración de Android mediante las herramientas de Flutter/Gradle antes de compilar.
5. Instalar Firebase CLI y activar FlutterFire CLI. Iniciar sesión y generar la configuración para el nuevo proyecto:

```bash
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Verificar que los archivos generados correspondan al mismo proyecto de Firebase antes de ejecutar la aplicación. No es necesario publicar claves privadas, contraseñas ni credenciales de cuentas de servicio en el repositorio.

### 4. Ejecutar

Con un emulador iniciado o un dispositivo conectado:

```bash
flutter devices
flutter run
```

Para generar un APK de Android:

```bash
flutter build apk --release
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`. La configuración actual de Gradle utiliza la firma de depuración para la compilación release; para una distribución oficial se necesita configurar una firma de producción, verificar el permiso de Internet en el manifiesto de release y revisar la integración de Google.

**Plataformas:** el repositorio contiene proyectos de Flutter para Android, iOS, web y escritorio. La configuración de Firebase contempla Android, iOS, web, macOS y Windows; Linux no está configurado en `firebase_options.dart`. Las instrucciones se centran en Android. La presencia de archivos de plataforma no garantiza que todas las funciones, en particular Google Sign-In, estén disponibles sin configuración adicional.

## Guía de uso

1. Abre LUMINA y crea una cuenta o inicia sesión.
2. Accede a la sección **Consumos**.
3. Introduce el nombre, potencia, horas de uso diario y días de uso de un aparato.
4. Presiona **Calcular y Guardar**.
5. Consulta el resumen mensual y las gráficas en **Inicio**.
6. Administra los registros desde **Dispositivos**.
7. Configura los límites de consumo y gasto en **Notificaciones** desde el menú de ajustes.

## Estado del proyecto

- Versión declarada: **1.0.0+1**.
- El repositorio incluye integración con Firebase y la interfaz principal de LUMINA.
- Existe una prueba de widget de ejemplo que aún requiere adaptación a la aplicación desde `test/widget_test.dart`.

## Autores y colaboradores

Desarrollado por:

- Samuel Ceniceros Dorantes
- Christian Noe Esparza Meza
- Danna Paola Pacheco Marques
- Alan Jovany Cruz Perez
- Flor Lizbeth Estrada Hernandez

## Licencia

El repositorio no incluye actualmente un archivo de licencia explícita. Los permisos de reutilización y distribución deberán ser definidos por los autores.

---

<div align="center">

**LUMINA — Cada watt cuenta.**

</div>
