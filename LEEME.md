# MotoRuta – Bitácora de rodadas en moto

App en Swift + SwiftUI para registrar rodadas en moto y medir la inclinación
en las curvas con el sensor del iPhone.

## Cómo cumple el proyecto final

| Requisito | Dónde está |
|---|---|
| **Interfaz SwiftUI + 3 pantallas + navegación** | `ContentView` (inicio), `InclinometroView`, `RodadasListView`, `RodadaDetalleView`, `FormularioRodadaView`, conectadas con `NavigationStack`/`NavigationLink` y `sheet` |
| **Controles** | Botones, `TextField`, `DatePicker`, `Slider`, `List`, imágenes, `Gauge`, búsqueda |
| **Sensor** | `InclinometroModel` usa CoreMotion (gravedad del *device motion*) para calcular el ángulo de inclinación, guarda máximos izq./der. y avisa con sonido cuando pasa de 45° |
| **Gestos** | Tap (claxon en inicio), doble tap (reiniciar máximos), drag (simular inclinación si no hay sensor), swipe (borrar en la lista), pellizco (zoom a la foto) |
| **Multimedia** | Imágenes propias (moto, carretera, ícono), `PhotosPicker` para elegir foto de la galería, sonidos `motor.wav`, `claxon.wav`, `alerta.wav` |
| **Almacenamiento** | SwiftData (`Rodada.swift`): crear, consultar, editar y eliminar; la foto se guarda con el registro |
| **Validaciones** | Nombre obligatorio (máx. 40), km numéricos entre 0 y 2000, fecha no futura |
| **Permisos** | `NSMotionUsageDescription` y `NSPhotoLibraryUsageDescription` en la configuración del target |

Nota: en el simulador/Appetize no hay sensor de movimiento; la app lo detecta y
permite simular la inclinación arrastrando la moto. En un iPhone real usa el sensor.

## Cómo obtener el .ipa con Codemagic (sin Mac)

Codemagic no acepta zips directamente: lee el proyecto desde un repositorio de GitHub.

1. Crea un repositorio en github.com y sube **el contenido de esta carpeta** de modo que
   `codemagic.yaml` y `MotoRuta.xcodeproj` queden en la raíz del repositorio (no dentro de otra carpeta).
2. Entra a codemagic.io, inicia sesión con GitHub y elige **Add application** → tu repositorio.
3. Cuando pregunte el tipo de proyecto, elige **iOS App** / "Other"; Codemagic detecta `codemagic.yaml`.
4. Presiona **Start new build**, elige el workflow **MotoRuta - IPA y Appetize** y espera (~5–10 min).
5. Al terminar, en la sección **Artifacts** descarga:
   - `MotoRuta-Appetize.zip` → súbelo a Appetize.
   - `MotoRuta.ipa` → IPA sin firmar (para iPhone real hay que firmarlo, p. ej. con Sideloadly).

## Alternativa: GitHub Actions (gratis)

1. Crea una cuenta en github.com y un repositorio nuevo (puede ser privado).
2. Sube **todo el contenido de esta carpeta** (incluida la carpeta oculta `.github`).
   Lo más fácil: instalar GitHub Desktop, clonar el repo, copiar los archivos y hacer *push*.
3. Entra a la pestaña **Actions** del repositorio. Se ejecuta "Compilar MotoRuta" (~5 min).
4. Cuando termine con palomita verde, abre la ejecución y descarga **MotoRuta-compilado**. Contiene:
   - `MotoRuta-Appetize.zip` → súbelo a **Appetize** (es el build de simulador que pide Appetize).
   - `MotoRuta.ipa` → IPA para iPhone, **sin firmar**. Para instalarlo en un iPhone real hay que
     firmarlo con un Apple ID (por ejemplo con Sideloadly o AltStore).

## Con una Mac (laboratorio)

Abre `MotoRuta.xcodeproj` en Xcode 15 o superior y presiona ▶︎, o ejecuta `./compilar_ipa.sh`.
