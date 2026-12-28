# Offline-Shader für SDL GPU

Im Projektstamm mit Python 3.9 oder neuer, `glslc` und `spirv-cross` im Suchpfad ausführen.
Der getestete macOS-Build verwendet Homebrew `shaderc 2026.5` und `spirv-cross 1.4.370.0`.

```sh
python3 scripts/shaders/compile.py --report build/shader-layout.txt
python3 scripts/shaders/compile.py --check
```

Der Compiler übersetzt alle `.vs` und `.fs` direkt unter `--source` (Standard `shaders`).
`--output` ist standardmäßig dessen Unterordner `gpu`. Je Quelle entstehen etwa `world.vs.spv`
und `world.vs.metal`. Die gemeinsame `bindings.txt` und `inputs.txt` gehören mit beiden Formaten in Git.
Die Release-Pipeline übernimmt die versionierten Dateien unter `shaders/` in die signierte Welt.
Die CI prüft mit `python3 scripts/shaders/check.py` auf allen drei Systemen, ob Quelltexte,
Includes, Übersetzer und beide Shaderformate zusammenpassen. Für die strengere Prüfung
`--check` baut der Entwicklungsrechner die Shader neu und vergleicht jedes Byte.
Der optionale Layoutbericht bleibt im Build-Verzeichnis. Die [Beleuchtungspässe](lighting.md)
beschreiben die Programmpaare, Matrizen, Farbwerte und SDL-Slots des Renderers.

`rpc::gpu::loadShader("world.vs")` wählt anhand des SDL-Geräts SPIR-V mit Einstieg `main`
oder MSL mit `rpc_main`. Metal kompiliert MSL über den Systemtreiber. Der Client braucht weder
externe Shaderwerkzeuge noch einen Netzwerkdienst. Der Aufrufer gibt das Ergebnis mit
`SDL_ReleaseGPUShader` frei.

## Gemeinsame GLSL-Quellen

- `glslc -E -std=450 -DRPC_GPU=1` wertet Bedingungen und verschachtelte `#include "datei.glsl"`
  vor der Bindungsvergabe aus. Im OpenGL-Pfad bleibt `RPC_GPU` undefiniert. Unterschiede bei
  Clipraum, UVs und Farben gehören in die Quellen. Der Compiler setzt keine Achsenumkehr.
- Für neue Vertexattribute die Location angeben, etwa `layout(location = 6) in vec3 point;`.
  Die bekannten raylib-Attribute behalten ihre Nummern. Einfache Ein- und Ausgaben einzeln
  deklarieren. Gleichnamige Varyings teilen sich eine Location, auch bei Teilmengen wie im
  Abdeckungspass. Fragmentziele erhalten freie Nummern in Deklarationsreihenfolge.
- Pro Stufe bis zu 16 kombinierte Sampler, 8 schreibgeschützte Storage-Buffer und 4 Uniform-Blöcke
  jeweils ab SDL-Slot 0 in Quellreihenfolge deklarieren. Für jedes Samplerpaar eine eigene
  Deklaration verwenden. Sampler-Arrays, Multisample-Sampler und Storage-Texturen werden
  nicht unterstützt. Der Bericht bewahrt den GLSL-Typ einschließlich `Shadow`.
- `layout(std140) uniform` belegt je einen Slot. Lose Uniforms bilden zusammen den anschließenden
  Block `Draw`. Der Bericht nennt Byte-Offsets relativ zur jeweiligen Struktur, Array- und
  Matrix-Strides sowie `push` als auf 16 Byte aufgerundete Größe für `SDL_PushGPU*UniformData`.
  GLSL-`bool` belegt dort vier Byte. In C++ Größen und Offsets mit `static_assert` absichern.
- [SDL 3.4.22 bindet unter Vulkan pro Uniform-Slot 4096 Byte](https://github.com/libsdl-org/SDL/blob/release-3.4.22/src/gpu/vulkan/SDL_gpu_vulkan.c#L71).
  Größere Blöcke wie die Lampenliste als `layout(std140) readonly buffer Lamps { ... };` anlegen
  und über `SDL_BindGPU*StorageBuffers` binden. Auch bei `std430` in der Quelle erzeugt der Compiler
  für diese Buffer das in [SDL 3.4.22](https://github.com/libsdl-org/SDL/blob/release-3.4.22/include/SDL3/SDL_gpu.h#L978)
  vorgesehene `std140`. Bei einem Wechsel zu Storage ändern sich die nachfolgenden Uniform-Slots.
  Für ein Array variabler Länge zeigt der Bericht die Größe mit der Elementzahl `N` an.

## Bindungen und Prüfung

`glslc --target-env=vulkan1.0 -O0 -Werror` erhält deklarierte Ressourcen. `-O` kann einzelne
Bindings entfernen. Die [SDL-Bindungsreihenfolge](https://wiki.libsdl.org/SDL3/SDL_CreateGPUShader)
wird mit `spirv-cross --reflect` geprüft. Vertexshader verwenden Set 0 für Sampler und danach
Storage-Buffer, Set 1 für Uniforms. Fragmentshader verwenden dafür Set 2 und 3.

Für macOS setzt SPIRV-Cross `--msl --msl-version 20100 --msl-decoration-binding`.
Textur und Sampler teilen dieselbe Nummer. `--msl-resource-binding` setzt Storage-Buffer
hinter die Uniform-Buffer. `--msl-pad-fragment-output` erlaubt etwa eine `vec2`-Ausgabe auf
einem RGBA-Ziel. Bei `metal=unused` entfällt der Parameter in MSL. Den Slot in der SDL-Tabelle
trotzdem belegen, damit spätere Indizes auf beiden Plattformen übereinstimmen.

Die erste Zeile der `bindings.txt` kennzeichnet die Formatversion. Jede weitere Zeile enthält
Dateiname, Anzahlen für Sampler, Storage-Texturen, Storage-Buffer und Uniform-Buffer sowie je
eine CRC32 für SPIR-V und MSL. Die CRC umfasst den Zeilenanfang bis zur letzten Anzahl und den
jeweiligen Code. Sie erkennt vermischte Buildstände. Das signierte Manifest prüft die Herkunft.

## CI und fensterloser Test

Auf einem Build-Runner dieselben Werkzeugversionen wie beim Erzeugen verwenden und mit LF
auschecken. `--check` baut im Speicher neu und meldet fehlende, abweichende oder verwaiste
Shaderdateien. Nach einer Umbenennung alte Ausgaben gezielt entfernen. Shaderfehler brechen
vor dem Schreiben der Assets ab. Die Compiler-Tests benötigen keine GPU.

```sh
python3 tests/shader_compiler.py -v
python3 scripts/shaders/compile.py --check --report build/shader-layout.txt
```

Auf einem Rechner mit SDL 3.4, C++20, `pkg-config` und einer GPU lässt sich der echte Loader
ohne Spiel, Fenster oder Swapchain prüfen. Für einen isolierten Build unter macOS genügen
folgende Befehle.

```sh
python3 scripts/shaders/compile.py --output build-next-shader/shaders/gpu --report build-next-shader/layout.txt
c++ -std=c++20 -O2 -Inative scripts/shaders/smoke.cpp native/gpu/shader.cpp \
    $(pkg-config --cflags --libs sdl3) -o build-next-shader/smoke
(cd build-next-shader && ./smoke metal)
```

`smoke vulkan` prüft den SPIR-V-Pfad. Ohne weitere Argumente erstellt der Test die Pipelines
für die Renderer-Paare einschließlich Ink, Postprozess, HDR-Entwicklung und dem Löschen einzelner Lampenkacheln.
Er prüft `person.fs` auch mit reinem Tiefenziel für Schatten mit Alphatest. Beim Materialpass
liest er Farbe und Rauheit einer 8 × 8 Pixel großen Graskachel zurück und bricht bei fehlender
Ausgabe ab.

Für einen Teilbestand lassen sich die vorhandenen Paare einzeln angeben, etwa
`./smoke metal world.vs world.fs ink.vs ink.fs` oder `./smoke metal screen.vs bake.fs`.
