# RoleplayCity

Copyright © 2026 Frank Hildebrandt und die Mitwirkenden von RoleplayCity

Für den eigenen Quellcode, die Skripte, Dokumentation und die im Projekt erstellten Spielinhalte gilt, soweit am jeweiligen Bestandteil nichts anderes angegeben ist, die [GNU General Public License, Version 3](LICENSE) (SPDX `GPL-3.0-only`). Du darfst sie unter diesen Bedingungen verwenden, ändern und weitergeben. Das Programm wird ohne Gewährleistung bereitgestellt.

Zum [Quellcode](https://github.com/frankhildebrandt/roleplaycity) gehören die Build-Skripte, die Lua-Pakete, die [Blender- und Modellquellen](examples) sowie die [Werkzeuge für den Export](scripts). Verwende bei einem Binärpaket den zugehörigen Stand des Repositorys. Der Spielzugang zur betriebenen Insel ist von der Softwarelizenz unabhängig.

## Übernommene Inhalte und Werkzeuge

- Die [Figuren, Formdaten und Texturen von MakeHuman und MPFB](assets/characters/README.md) stehen unter CC0 1.0. Die Quellen, Urheber und Schritte zur Aufbereitung sind dort aufgeführt. Die Freigabe der Quelldaten bleibt bestehen.
- Gehen und Laufen richten sich nach eigenen Auswertungen der CMU Graphics Lab Motion Capture Database und der Datensätze von Fukuchi, Fukuchi und Duarte (CC BY 4.0). Die [Übersicht](docs/gangreferenzen.md) nennt Quellen, Lizenzen und Danksagung. Aufnahmen werden nicht ausgeliefert.
- Die Grundmuster der [erzeugten Materialien](shaders/patterns.glsl) sind aus [slop3.js](https://github.com/frankhildebrandt/slop3.js) von Frank Hildebrandt nach GLSL übertragen. slop3.js steht unter der MIT-Lizenz.
- Die räumliche Sprachwiedergabe nutzt die auf 48 kHz umgerechneten Messungen von Bill Gardner und Keith Martin, [HRTF Measurements of a KEMAR Dummy-Head Microphone](https://sound.media.mit.edu/resources/KEMAR.html), MIT Media Laboratory. Copyright 1994 by the MIT Media Laboratory. Die Nutzung ist bei Nennung der Autoren frei.
- Die Kantenglättung SMAA übernimmt [Shader](shaders/smaa/SMAA.hlsl) und [Tabellen](assets/smaa) von Jorge Jimenez, Jose I. Echevarria, Belen Masia, Fernando Navarro und Diego Gutierrez ([Quelle](https://github.com/iryoku/smaa), [MIT](shaders/smaa/LICENSE.txt)).
- Die Objektbibliothek entsteht aus eigenen Modellen und Rezepten. Blender, Greenware, Marmor, NumPy und Pillow dienen zur Bearbeitung. Für Systemschriften verwendet das Spiel lokal installierte Dateien.
- Das neue Leuchtturm-Motiv wurde für RoleplayCity mit OpenAI Image Generation erzeugt. Die Inselansichten sind Aufnahmen aus dem Spiel.

## Bibliotheken

Die Bibliotheken behalten ihre jeweiligen Lizenzen. Bei der Weitergabe gebauter Programme gehören die zugehörigen Lizenz- und Urheberhinweise zum Paket.

| Bestandteil | Lizenz und Quelle |
| --- | --- |
| LuaJIT einschließlich Lua | [MIT](https://luajit.org/luajit.html) |
| sol2 | [MIT](https://github.com/ThePhD/sol2/blob/v3.5.0/LICENSE.txt) |
| ENet | [MIT](https://github.com/lsalzman/enet/blob/v1.3.18/LICENSE) |
| ReactPhysics3D | [zlib](https://github.com/DanielChappuis/reactphysics3d/blob/v0.10.2/LICENSE) |
| raylib mit GLFW | [zlib/libpng](https://github.com/raysan5/raylib/blob/6.0/LICENSE) und Hinweise der eingebundenen Komponenten |
| Zstandard | [BSD-3-Clause](https://github.com/facebook/zstd/blob/v1.5.7/LICENSE) |
| SDL3 | [zlib](https://github.com/libsdl-org/SDL/blob/main/LICENSE.txt) |
| Opus | [BSD-3-Clause und ergänzende Hinweise](https://opus-codec.org/license/) |
| Go, OAuth2 und Systemintegration | [BSD-3-Clause](https://go.dev/LICENSE) |
| WebSockets | [Coder, ISC](https://github.com/coder/websocket/blob/v1.8.17/LICENSE.txt) und [Gorilla, BSD-2-Clause](https://github.com/gorilla/websocket/blob/v1.5.3/LICENSE) |
| DiscordGo | [BSD-3-Clause](https://github.com/bwmarrin/discordgo/blob/v0.29.0/LICENSE) |
| go-oidc und go-jose | [Apache-2.0](https://github.com/coreos/go-oidc/blob/v3.22.0/LICENSE) und [Apache-2.0](https://github.com/go-jose/go-jose/blob/v4.1.8/LICENSE) |

Die ursprünglichen Quellen der C++-Bibliotheken sind in [CMake](cmake/dependencies.cmake), im [Physikmodul](cmake/physics.cmake) und im [vcpkg-Manifest](vcpkg.json) benannt. Die Anpassung für schlafende Mac-Bildschirme erfolgt beim Konfigurieren des Builds in CMake.

Die genauen Modulstände und Prüfsummen für Launcher, Zugangsdienst, Auslieferung und Community-Bot stehen in [go.mod](go.mod) und [go.sum](go.sum). Die Build-Pakete enthalten die Lizenztexte und den Link zu ihrem jeweiligen Quellstand unter `licenses/`. Im macOS-Launcher liegt dieses Verzeichnis in `Contents/Resources/`.
