# M3 Render — Wissen für neue Chats

Stand: 26. Dezember 2026. Diese Datei ist der Einstieg für jeden neuen Chat ohne Vorkontext. Sie beschreibt Wasser, Wellen, Sonne, Schatten, Pflanzen, Items, das Debuggen und die festen Regeln des Nutzers. Der große Umbau für Tempo und Fehler vom 25.12. steht im Abschnitt „Architektur und Tempo“. Am 25.09. wurde das Projekt aufgeräumt: Der frühere PyTorch-Bildübersetzer, die Capture-Tools, Datasets, Shaderpacks und die alten Notizen `PROGRESS.md`, `STATUS.md`, `HANDOFF.md` und `SHADER_LAB.md` liegen jetzt außerhalb des Repos in `../m3render-archive/`. Im Repo ist nur noch der Mod.

## Regeln des Nutzers (immer einhalten)

- Antworten auf Deutsch, knapp.
- `play-instance/` gehört dem Nutzer (seine Welten, seine Config). Nie löschen, nie neu aufsetzen. Tests laufen in `lab-instance/`.
- **Nie** `session.lock` löschen.
- Nur Clients schließen, die man selbst gestartet hat, und nur mit `kill -TERM <pid>`, nie `kill -9`.
- Vor einem neuen Lab-Lauf den eigenen, vorherigen Lab-Client beenden (SIGTERM) und warten, bis der Prozess weg ist.
- Lab- und Schattentests bei `time set day` (Morgensonne), nicht mittags. Das Lab macht das schon.
- Kein Testfenster auf dem Bildschirm, während der Nutzer spielt. Lab-Clients deshalb immer mit `--hidden` starten (siehe „Versteckter Client“).
- Kein Commit, kein Push ohne Auftrag.
- Die Nutzer-Config `play-instance/config/m3render.json` gehört dem Nutzer. Nicht überschreiben. Für Tests `--set` im Lab nehmen (siehe unten).

## Was das Projekt ist

Fabric-Client-Mod für Minecraft **26.4.1, 26.4, 26.3** (Vulkan, siehe „Minecraft 26.x“) und **1.21.4** (Mojang-Mappings, Fabric 0.16.14, Sodium, Iris installiert aber aus) auf einem MacBook M3 Pro. Minecraft rastert die Welt weiter mit OpenGL/Sodium. Danach übernimmt **Metal Compute** die komplette Beleuchtung: Schatten, AO, GI, Himmel, Wolken, Wasser, Explosionen, Bloom und Tonemapping. Kein Iris-GLSL-Pack.

Ablauf pro Frame:

1. Ein Mixin macht die Vanilla-Lightmap weiß. Der Farbpuffer ist damit fast reine Albedo.
2. `LevelRendererMixin` ruft `captureOpaque` auf, bevor transluzentes Wasser gezeichnet wird. So hat der Shader Tiefe und Farbe **unter** dem Wasser (`opaqueDepthTex`).
3. Nach `renderLevel` kopiert der Mod Farbe und Tiefe in IOSurfaces und ruft `nProcess` auf.
4. Metal-Pässe, in dieser Reihenfolge (mehrere laufen gleichzeitig, siehe „Architektur und Tempo“): `oceanRows`/`oceanColumns`/`oceanMips` (FFT-Ozean), `cloudLightFill` (Licht in den Wolken), `skyDome` (Atmosphäre und Wolken in einer Richtungskarte), `cloudView`/`cloudResolve` (Wolken im Bild), `cloudShadeMap` (Wolkenschatten), `puddleUpdate`, `probePass` (Schatten/AO/GI, halbe Auflösung; ein zweites Mal für den Behind-Pass), `probeFilter`, `rayPass` (Sonnenstrahlen, Gischt), `seaBeam` und `seaTrace` (wo trifft der Strahl das Meer), `lightScene` als Behind-Pass (halbe Auflösung) und als Hauptpass (lineares HDR), Bloom, `composite` (Belichtung, ACES, Gamma, Grade), `smoothEdges`.
5. Ergebnis zurück in den Game-Farbpuffer, vor Hand und HUD.

### Wichtige Dateien

Das Gradle-Projekt liegt im Projektordner selbst. Aufbau:

| Ordner | Inhalt |
| --- | --- |
| `src/main/java/m3render/` | Java-Seite des Mods (Fabric, Mixins, Menü, Voxel-, Wasser- und Schattendaten) |
| `src/main/resources/` | `fabric.mod.json`, Mixin-Config, Relief-Karten, Sprachdateien |
| `native/` | `Shaders.metal` (alle Kernel), `m3metal.mm` (JNI/Metal), `build.sh` |
| `scripts/` | `run_shader_lab.py`, `launch_client.py`, Generatoren für Relief-Karten, `requirements.txt` |
| `scripts/benchmark/` | Tour-Szenen, Benchmark-Lauf, Bildvergleich-Generator |
| `scripts/science/` | Plots für das README-Kapitel „The science behind it“ (`docs/images/science/`). Ozean und Wassertabelle kommen über `Dump.java` aus den Klassen der Mod, die übrigen Kurven nutzen Formeln und Konstanten aus `Shaders.metal`. Nach Änderungen an diesen Konstanten neu zeichnen und README-Formeln prüfen |
| `docs/` | Diese Datei, `benchmark.md`, `images/` für die README |
| `lab-instance/` | Test-Instanz (nicht im Git): Welten `capture_ground` (Lab-Fläche) und `tour` (Benchmark mit Villa), Mods, Complementary-Zip |
| `play-instance/` | Spiel-Instanz des Nutzers (nicht im Git) |

Pfade unten relativ zum Projektordner.

| Datei | Rolle |
| --- | --- |
| `native/Shaders.metal` (~7400 Zeilen) | Alle Kernel. `lightScene` ab ca. Zeile 5100 ist der Kern. |
| `native/m3metal.mm` (~2800 Zeilen) | JNI, Texturen, Pipelines und Varianten, Uniform-Struct (`p[...]`-Indizes), Uploads, Reihenfolge der Pässe (`nProcess`) |
| `PostPipeline.java` | Pro Frame: Uniform-Array `params[]` füllen, Debug-Dump steuern, Ozeanspektrum neu bauen |
| `M3Settings.java` | Alle Einstellungen, JSON Laden/Speichern, Presets LOW/MEDIUM/HIGH/ULTRA (alte Namen FAST/BALANCED/FANCY/CINEMA werden beim Laden umgesetzt) |
| `gui/M3ShaderOptionsScreen.java` | O-Menü, Tabs Grade/Light/Sky/Water/Surf/Blast/Blocks/Looks |
| `BlockRelief.java`, `RainPuddles.java` | Geschnitzte Blöcke, Regen/Pfützen |
| `ExplosionFx.java`, `LightningFx.java` | Explosionen und Blitze (siehe „Tiefenschärfe, Blitze, Explosionen, Lampen“) |
| `FarLand.java`, `mixin/SodiumOcclusionCullerMixin.java` | Farbe des Landes hinter dem Weltrand, Land unter der Kamera beim Fliegen |
| `VoxelGrid.java` | 192×128×192 Voxel-Volumen (Opazität, Blocklicht, Himmelslicht, Material) plus Pflanzen-Volumen |
| `PlantModels.java` | Echte Quads der Pflanzenmodelle für Pflanzenschatten |
| `SunShadowMap.java`, `EntityShadows.java` | Schatten von Mobs, Spielern, Items |
| `WaterMap.java` | 1024² Draufsicht aller Wasseroberflächen: Klasse, Tiefe, Strömung, Einlauf-Distanz, Dünungskarte |
| `WaterOptics.java` | Absorption/Streuung der 8 optischen Wassertypen |
| `OceanSpectrum.java` | JONSWAP-Spektrum für die FFT, Wellenhöhe skaliert |
| `DebugScene.java`, `DebugDump.java` | Shader Lab und F8-Dump |
| `Atmosphere.java`, `mixin/FogRendererMixin.java` | Dimension (Oberwelt/Nether/End), Dunst am Weltrand, Mondphase, Nordlicht; schiebt den Vanilla-Nebel weg |
| `AutoResolution.java` | Target FPS: senkt die Render Scale, wenn das Spiel langsamer ist |
| `SpriteUploads.java`, `mixin/TextureAtlasMixin.java`, `mixin/NativeImageMixin.java` | Animierte Blocktexturen über einen Pixel-Buffer statt direkt in den Atlas |
| `Workers.java` | Hintergrund-Threads für Voxel- und Wasserscan |
| `HiddenClient.java`, `mixin/GLXMixin.java`, `mixin/WindowMixin.java` | Testclient ohne Fenster |
| `Surf.java` | Zeitplan der Surf-Sets auf der CPU |
| `scripts/run_shader_lab.py` | Lab-Start von außen |

Der Metal-Quelltext wird **zur Laufzeit** kompiliert (`nInit(metalSource)` aus dem Jar). Es gibt lokal keine Offline-Metal-Toolchain. Compile-Fehler stehen im Lab/F8-`info.txt` unter `metalError`. Leer heißt: Shader kompiliert.

### Uniform-Layout (Java `params[i]` = `p[i]` in `m3metal.mm`)

Neue Werte brauchen drei Stellen: `params[]` in `PostPipeline.fillParams`, das Feld im `Uniforms`-Struct **in beiden** Dateien (`Shaders.metal` und `m3metal.mm`, gleiche Reihenfolge) und die Zuweisung aus `p[...]` in `m3metal.mm`.

- 12–14 Sonne in View-Space, 38–40 Sonne in Weltkoordinaten, 34 `debugMode`, 35–37 Kameraposition
- 98–104 Voxel-Ursprung, Größe, gültig
- 107 Spielzeit, 117 `waves` (All Waves), 118–122 Wasserfarbe
- 220/221 Sun Rays / Glare, 238/239 Shadow-Map bereit/Größe, 240–291 Explosionen
- 292–295 GI, AO-Qualität, Schattenqualität, Unterwasserstrahlen
- 300–312 Wasser: Distanz, WaterMap bereit/Zentrum, `oceanTime`, Wind, Windrichtung (cos/sin der Laufrichtung), Schaum, Klasse/Typ an der Kamera
- 313–384 `WaterOptics`-Tabelle (8 × 9 Floats)
- 400 + Klasse × 8: pro Gewässerklasse Wellen, Farbwahl, RGB, Klarheit, Inflow-Höhe, Inflow-Reichweite
- 440 Ozean-Wellenhöhe, 441 Meeresoberfläche (Y), 442 Breaking, 443 Dünungs-Skalierung
- 444 `stoneRelief` (Cobblestone-Relief), 445–457 Regen/Pfützen (siehe unten)
- 458 `fallWobble`, 459 `fallStreaks`, 460 `rainDrops` (0 bei Vanilla Rain), 461 `rainDropLength`, 462 `rainDropOpacity`, 463 `rainDropTint`. 464 `fallImpact`. 465 `camDepth` (Blöcke Wasser über der Kamera, `PostPipeline.waterDepthAbove`). 466–473 Surf (siehe Surf-Sets). 474 `perfSkip` (nur Lab), 475 `renderScale`, 476 `wetActive` (`RainPuddles.wetPossible`). 477–479 frei.
- 480–487 Wolken. 488 `hazeEnd`, 489 `moonPhase`, 490 `stars`, 491 `aurora`, 492 `rainbow` (`Atmosphere.fill`). 493 `dof`, 494 Blende (`dofStop`), 495 `dofFocus`. 496–511 Grading (`ColorGrade.write`: 496 temp, 497 tint, 498 sat, 499 vibrance, 500 contrast, 501 mid, 502 black, 503 high, 504–506 Schatten-Tint RGB, 507–509 Licht-Tint RGB, 510 `gradeAmount`, 511 frei). 512 `shadowSoft`, 513 `shadowDist`, 514 Probe-Teiler (1 voll, 2 halb, 4 viertel). 516 `rtOn`, 517 `rtGi`, 518 RT-Strahlen (2/4/8), 519 `rtDist`, 520 `rtRefl`. 521 `seaNear`, 522 `reliefDistance`, 523 `cloudShadows`, 524 `worldKind` (0 Oberwelt, 1 Nether, 2 End), 525–527 `hazeColor`. 528–559 `rimSea` (32 Richtungen, offenes Meer am Weltrand), 560 `rimType` (Wassertyp dort), beide aus `WaterMap.rim`. `kParamCount` und `PostPipeline.params`: **600**.
- 561–584 `farLand`: Farbe des Landes in 8 Richtungen (`FarLand.java`).
- 585–592 `boltData`, 593/594 `boltKind` (hellster Blitz, `LightningFx`), 595 `rainHaze`, 596 `lampGlow`. 597–599 frei.
- Nur in `m3metal.mm` gefüllt (`prepareSky`), nicht aus `params[]`: `skyPhase`, `skyWhole`, `skyFull`, `skyKeep`, `skyMirror`.
- Prüft ein neuer Shaderzweig Regen, Nässe, Unterwasser, Ray Tracing, Surf, Explosionen oder Meer, dann über die Zugriffsfunktionen (`rainNow(u)`, `groundWet(u)`, `underwater(u)` …), nie direkt über `u.…`. Sonst fällt der Zweig in den Varianten nicht weg.

## Minecraft 26.x (Vulkan)

Es gibt zwei Linien mit je eigenem Quellbaum:

| Branch | Minecraft | Renderer | Java | Worktree |
| --- | --- | --- | --- | --- |
| `main` | 1.21.4 | OpenGL, Übergabe über IOSurfaces | 21 | `m3render/` |
| `mc26` | 26.4.1 und 26.4 (eine Jar), 26.3 (eigene Jar) | Vulkan, geteilte Texturen | 25 | `m3render-mc26/` |

Der Rest dieser Datei beschreibt die Technik beider Linien. Pfade, Startbefehle und alles zu OpenGL gelten für 1.21.4. Für 26.x gilt:

- **Nur Vulkan** (Wunsch des Nutzers: „wenn es vulcan gibt dann ist ne vulcan version doch viel sinniger als wieder opengl“). `VulkanBridge` holt über `VK_EXT_metal_objects` das MTLDevice und die MTLTextures des Spiels. Eine Timeline-Semaphore ist als MTLSharedEvent exportiert: `handOver()` signalisiert nach der Arbeit des Spiels, Metal wartet darauf, `takeBack()` lässt das Spiel auf Metal warten. Die CPU wartet nie, nichts wird kopiert.
- `VulkanFeatureSetsMixin` schaltet die Erweiterung ein. `PreferredGraphicsApiMixin` lässt „Default“ auf dem Mac zuerst Vulkan nehmen (26.3 nähme sonst OpenGL). Nach einem Absturz beim Start stellt Minecraft selbst auf OpenGL um. Dann bleibt der Mod aus und zeigt beim Betreten der Welt einen Hinweis (`M3RenderMod.tellFailure`).
- Die Tiefe des Spiels ist umgekehrt (1 nah, 0 fern). `PostPipeline` rechnet die Projektion um, die Shader sind gleich geblieben.
- Unterschiede zwischen 26.3 und 26.4 liegen in `src/compat/26.3/java` und `src/compat/26.4/java` (`Compat`, `gui/Panel*`, `mixin/HiddenWindowMixin`). Alles andere ist gemeinsam.
- Pflanzen erben von `VegetationBlock`. `BushBlock` ist in 26.x nur noch ein einzelner Block.

Bauen (im Worktree `m3render-mc26/`, `JAVA_HOME` auf JDK 25):

```sh
./gradlew build            # build/26.4/libs/m3render-<version>+mc26.4.jar
./gradlew build -Pmc=26.3  # build/26.3/libs/m3render-<version>+mc26.3.jar
```

Testen:

- `scripts/run_shader_lab.py --hidden --version 26.4.1 --instance <Ordner>`. Spieldateien mit Fabric Loader 0.20.1 kommen aus `M3RENDER_MINECRAFT_DIR`.
- Die Instanz muss auf einer APFS-Platte liegen. Beim Umwandeln alter Welten scheitert Minecraft auf exFAT an den `._*`-Dateien. Die Fragen zum Umwandeln beantwortet der versteckte Client selbst. Immer mit einer Kopie der Welt arbeiten: eine umgewandelte Welt läuft nicht mehr in 1.21.4.
- Pseudo-Befehl `#window <Breite> <Höhe>` ändert die Fenstergröße mitten im Lauf.
- **Benchmark** (`docs/benchmark-vulkan.md`, 26.12.): `scripts/benchmark/run_versions.py` und `report_versions.py`, 17 Tour-Szenen, `surf=false`. Version 1.1.1: LOW 169, MEDIUM 110, HIGH 74, ULTRA 69 fps. Ein versteckter Client kommt unter Vulkan nie über 120 fps (Display-Takt, auch ohne VSync). fps-Werte um 120 aus dem Lab sind also der Deckel, keine Leistung. Der Hilfs-Mod `scripts/benchmark/uncapped` überspringt die Ausgabe ans Fenster und gehört nur in Test-Instanzen.
- Iris schaltet ein Pack, das nicht kompiliert, still ab und meldet weiter „an“ (`renderer=iris`). Im Log nach „disabling shaders“ suchen; `run_versions.py` tut das.
- `skyDarken=0` in `info.txt` sowie die MoltenVK-Warnung „does not support disabling primitive restart“ sind harmlos.

## Veröffentlichen

1. Version in `gradle.properties` erhöhen, beide Jars bauen, testen, `CHANGELOG.md` ergänzen, committen und pushen (nur mit Auftrag).
2. Release mit den fertigen Jars anlegen: `gh release create v<Version> --target mc26 --notes-file <Text> <Jars>`. Eine Jar heißt immer `m3render-<Version>+mc<Minecraft-Linie>.jar`.
3. Der Workflow `.github/workflows/publish.yml` lädt genau diese Jars zu Modrinth, CurseForge und Nexus Mods hoch. Er baut nichts selbst. Von Hand starten: Actions → Publish → Run workflow, oder `gh workflow run publish.yml -f tag=v<Version>`, auch nur für einzelne Seiten.
4. Planet Minecraft und das Minecraft Forum haben keine Schnittstelle. Dort Datei, Text und Links von Hand anpassen. Vorlage für alle Beschreibungen ist `docs/CURSEFORGE.md`. Planet Minecraft hat nur eine Datei (immer die neueste Linie), die anderen verlinken auf die GitHub-Releases. Im Forum ist `[size=…]` in Pixeln, `[header]` und `[hr]` zeigt es als Text an.
5. Beschreibungstexte ändert der Workflow nirgends, er lädt nur Dateien hoch.

Eine neue Minecraft-Linie braucht einen Eintrag in der Matrix des Workflows. Nexus kann nur bestehende Dateien fortschreiben: die erste Datei einer Linie dort von Hand hochladen (Zip, `.jar` geht nicht) und ihre „File ID“ aus „Advanced“ unter `nexus:` eintragen. Bei einem Release nimmt der Workflow die Fassung aus dem Tag, bei „Run workflow“ die vom gewählten Branch. Beide Branches gleich halten.

Die Schlüssel liegen als Secrets im GitHub-Repo (`MODRINTH_TOKEN`, `CURSEFORGE_TOKEN`, `NEXUSMODS_API_KEY`), nie in Dateien.

## Architektur und Tempo (25.12.)

Zusammen etwa doppelt so schnell wie der Stand davor, und die Ruckler sind weg. Regeln und Gründe:

**CPU und GPU**

- **Ein Metal-Frame in der Warteschlange, nicht mehr** (`waitForGpu` am Anfang von `nProcess`). Vorher lief die CPU drei bis vier Frames voraus und stand dann für alle zusammen still, etwa 100 ms. Das waren die Frame-Spitzen ab MEDIUM (P99 65–110 ms, jetzt 13–18 ms).
- **Uploads warten auf niemanden**: Voxel, Pflanzen, WaterMap, Dünungs- und Regenkarte liegen in gemeinsamen Puffern (`MetalBackend.sharedBuffer`). Ein Hintergrund-Thread schreibt hinein, der Upload-Aufruf merkt sich nur den Bereich, und der nächste `nProcess` kopiert ihn am Anfang seines Command Buffers (`encodeUploads`). Solange `uploadBusy` gilt, darf niemand schreiben.
- **Animierte Blocktexturen** (`SpriteUploads`): Vanilla schreibt Wasser, Lava und Feuer 20-mal pro Sekunde direkt in den Atlas. Apples OpenGL wartet dafür auf jeden Frame, der den Atlas noch liest. Das war mehr als die Hälfte der Render-Thread-Zeit. Jetzt über einen Pixel-Buffer.
- **Farbe und Tiefe** werden in einem Draw mit zwei Zielen kopiert statt einzeln. `SavedGl` stellt den GL-Zustand danach wieder her.
- **ZGC** statt G1 im Startskript: G1 hielt das Spiel beim Laden von Chunks bis zu 130 ms an. 1 % Low beim Laden 58,6 statt 19–42 fps. Beim Spielen über den normalen Launcher muss der Nutzer `-XX:+UseZGC` selbst eintragen.

**Metal**

- **Varianten** (`variantFor`, Function Constants `kVariant`/`kState`): die großen Kernel (`lightScene`, `probePass`, `seaBeam`, `seaTrace`) werden für den Zustand des Frames neu gebaut. Alles, was Wetter, Ort oder Einstellungen ausschließen, fällt beim Kompilieren weg. Das bringt am meisten: HIGH 45 fps ohne, 78 mit. Der Bau läuft im Hintergrund, bis dahin rechnet der allgemeine Kernel. Debug-Ansichten und die `perfSkip`-Bits im Shader gibt es nur im allgemeinen Kernel.
- **Ein Encoder, gleichzeitige Pässe** (`struct Passes`, `MTLDispatchTypeConcurrent`): Pässe ohne Abhängigkeit laufen nebeneinander. Liest ein Pass, was ein anderer geschrieben hat, muss `pass.barrier()` dazwischen. Fehlt sie, flackert das Bild nur manchmal. Eigene Bytes (Puffer 5 bei `seaBeam`) erst **nach** `pass.begin` setzen.
- **Nur rechnen, was zu sehen ist** (`gSeen`): `lightScene` meldet, ob Wasser oder ein Wasserfall im Bild war. Ohne Wasser ruht die FFT, ohne Fall der Behind-Pass. Neues Wasser kommt einen Frame später.
- **FFT-Ozean**: Radix 4 in Threadgroup-Speicher, eine Zeile pro Threadgroup, statt vieler Einzelpässe.
- **Behind-Pass** in halber Auflösung: Man sieht ihn nur durch bewegtes, brechendes Wasser.
- **Meer** (`seaBeam`, `seaTrace`): `seaBeam` läuft pro Kachel aus 8×8 Pixeln einmal vor und liefert die Entfernung, bis zu der keiner der 64 Strahlen das Meer treffen kann. `seaTrace` sucht von dort aus den Treffer pro Pixel in einem kleinen eigenen Kernel. `lightScene` liest nur noch das Ergebnis; der Behind-Pass marschiert selbst ab `seaBeam`.
- **Überspringen in ganzen 8×8-Blöcken**: Die GPU rechnet in Gruppen. Ein Schachbrett aus übersprungenen Pixeln spart nichts.
- **Pfützen** ruhen, wenn nichts nass sein kann (`wettestLevel`, `wettestFilm`).
- **Kantenglättung** (`smoothEdges`): eigener Pass nach `composite` auf dem fertigen Bild, statt FXAA mitten im Grading.

**Welt**

- **Block-Relief nur in der Nähe** (`reliefDistance`): Eine geschnitzte Fläche hat bis zu 512 Dreiecke. Weiter weg sind die Blöcke flach, der Shader blendet das Relief vorher aus. Flache Gitterzeilen fallen auch in der Nähe weg. Sand behält seine Dünen überall, fern mit gröberem Gitter.
- **Voxel- und Wasserscan** laufen in eigenen Threads (`Workers`) und sind an Welt und Dimension gebunden. Ein Ergebnis aus der alten Dimension wird verworfen.

**Target FPS** (`targetFps`, 0 = aus, Tab Looks): `AutoResolution` senkt die Render Scale in Schritten von 0,05, solange das Spiel langsamer ist, und hebt sie wieder bis zum eingestellten Wert. Bringt ein Schritt nichts, begrenzt die CPU, und er wird zurückgenommen.

## Sonne, Himmel, Licht

- Sonnenrichtung: `PostPipeline.sunWorld()`. `getTimeOfDay` ist 0 um Mittag. Welt-Sonne = `(-sin a, cos a, 0)` mit `a = timeOfDay · 2π`. Früher war die Sonne um 90° verschoben. Das ist gefixt, nicht wieder einbauen.
- `skyRadiance` und `sunDisc`: eigene Atmosphäre mit Tag-, Dämmerungs- und Nachtpalette. Vanilla-Himmel und Vanilla-Wolken sind ersetzt.
- **Wolken** (26.12. neu gebaut, `cloudField`, `cloudDensity`, `cloudMarch`, `cloudLightFill`, `cloudView`, `cloudResolve`, `cloudOver` in `Shaders.metal`), nach rund 60 Referenzfotos (Cumulus, Unterseiten, Gegenlicht, Dämmerung, Regen, Blick aus dem Flugzeug). Nutzerwunsch: extrem realistisch, in erreichbarer Höhe, zum Durchfliegen.
  - **Maßstab:** Das Modell rechnet in Metern eines echten Himmels. `CloudLayer.scale = (cloudBase − 64) / 1000` Blöcke pro Meter: Die Basis liegt auf Block 300, sieht vom Meer aber aus wie eine Basis in 1000 m Höhe. Höhere Basis heißt also auch größere Wolken. Oberkante mit Standardwerten Y 720.
  - **Karten** (einmal beim Init auf der GPU, `buildCloudNoise`): `cloudWeatherGen` (2D, 38,4 km Kachel: R Bedeckung als vorzeichenbehaftetes Feld, G Höhe, B Bänke), `cloudShapeGen` (3D: R Türme, G Schwellen), `cloudDetailGen` (3D: R kleine Köpfe, G Fetzen), `cirrusGen`.
  - **Form:** `cloudField` ist über 0 innen, außen grob der Abstand zur nächsten Wolke. Damit springt der Strahl durch leere Luft. Die Verstärkung `gain` ist auf 1,9 begrenzt: Steiler wurden einzelne Wolken bei wenig Bedeckung glatte Brotlaibe. Ein frühes `return` ohne die 3D-Karte war langsamer als immer abtasten.
  - **Licht:** drei Boxen um die Kamera (`gCloudLight`, Zellen 1×/3×/9×) speichern Meter Wolke bis zur Sonne und zum Himmel. Pro Frame wird eine Box zu 1/128 erneuert; alle drei ab 15 Blöcken/s, alles auf einmal bei Zeitsprung. Dazu ein Nahblick pro Schritt für die Falten.
  - **Im Bild:** `cloudView` schießt einen Strahl pro 2×2 Pixel eines kleineren Bildes (`share` 3 / 2,5 / 2 je Qualität), `cloudResolve` setzt es über die Zeit zusammen. Unter ULTRA rechnet jeder Frame nur jeden zweiten 8×8-Block (`CloudStep.halved`). Dreht sich die Kamera um mehr als einen halben Strahl pro Frame, rechnen alle: Sonst lag beim Drehen ein Netzmuster in den Wolken.
  - `lightScene` legt dieses Bild vor den Himmel. `cloudOver` legt es vor Gelände und Meer, läuft aber nur, wenn `cloudView` zuletzt Wolken vor Geometrie sah (`seen[2]`).
  - **In der Wolke:** Rund ums Auge ziehen Schwaden vorbei (`close`, `wisp`), die Wolke ist dort dünner und heller. Ohne das war alles eine graue Fläche.
  - Die Schrittzahl (`most = cloudSteps · 2,2`) braucht nur ein Strahl, der waagerecht durch die Wolkenschicht läuft. Mit 1,4 zerfielen ferne Wolken dort in Punkte.
  - Cirrus: 2D-Schicht weit oben, entlang des Winds gestreckt, glüht bei tiefer Sonne. Regen und Gewitter: Decke tiefer, dicker und geschlossen, mit durchhängenden Bäuchen.
  - Settings (Tab Sky): Coverage (`clouds`), Cloud Type, Base Height (`cloudHeight`, Standard 300, JSON `cloudAltitude`), Thickness (`cloudThickness`, Standard 420, JSON `cloudDepth`), Detail, Drift Speed (Richtung = `windFrom`), Cirrus, Quality (steps). Die alten JSON-Schlüssel `cloudHeight`/`cloudThickness` (1100/2000) werden absichtlich nicht mehr gelesen. Cloud Shadows (`cloudShadows`, 0–1, Standard 0,6). Params 480–487 und 523. Presets: LOW 32 Schritte, MEDIUM 48, HIGH 64, ULTRA 80; Bedeckung 0,85 / 0,85 / 1,0 / 1,1 (HIGH und ULTRA hatten 1,2 und 1,35; das neue Modell zeigt bei gleichem Wert mehr Wolken).
  - Kosten (26.12., HIGH, 2560×1440, ohne Surf, alt → neu, je zwei Läufe im Wechsel): Dorf 85–86 → 81–85, Blick nach oben 115–116 → 113–114, Gegenlicht 101–102 → 100–101 fps. Regen 76 → 73, Gewitter 78 → 77, Nacht 94 → 93, Abend am Meer 86 → 86 (je ein Lauf). In und über den Wolken 100–137 fps.
- **Blick von oben** (26.12.): Zwischen den Wolken ist die geladene Welt eine kleine Scheibe.
  - `pastTheEdge` malt dahinter Land weiter (`farLandAt`, Wälder, unregelmäßige Küste, Wolkenschatten). Die Farbe kommt aus `FarLand.java`: Mittel der Landschaft in 8 Richtungen, Params 561–584.
  - `SodiumOcclusionCullerMixin`: Sodium verwarf alles Land, das tiefer als die Sichtweite unter der Kamera liegt.
  - `GameRendererMixin`: Far Plane reicht aus der Höhe bis zum Boden (höchstens 4096). Near Plane 0,5 statt 0,05, sobald die Kamera über der Bauhöhe ist; sonst reicht die Tiefe nicht und das Land bekommt Streifen. Die Hand behält 0,05.
  - Offener Himmel heißt im Shader Tiefe über `kOpenSky` (0,999995). Die alte Grenze 0,99995 hielt fernes Land für Himmel.
  - Der Dunst am Weltrand misst den waagerechten Abstand und verschwindet aus der Höhe. Die Mitte der Schattenkarte (`shadeCentre`) folgt der Kamera nur bis Y 160.
  - **Himmelskarte** (`skyDome`, 25.12.; ersetzt den alten `skyPass` in Viertelauflösung): Himmel und Wolken liegen in einer Karte aller Richtungen (`gSkyDome`, LOW 768², MEDIUM/HIGH 1024², ULTRA 1536²). Sie dient Spiegelungen, Sonnenstrahlen und dem Blick aus dem Wasser. Im Bild selbst stehen seit dem 26.12. der wolkenlose Himmel (`gClearDome`) und davor das Bild aus `cloudView`.
    - Wolken bewegen sich kaum. Ein Frame erneuert deshalb nur 1/16 der Texel, die das Wasser spiegelt, und 1/64 vom Rest. Unter Wasser, im Nether und im End auch 1/16 der Texel im Bild. Ein neuer Texel wird mit dem alten gemittelt (`skyKeep`), so verschwindet das Korn; bei starker Drift nicht, sonst schmiert es.
    - Bei Zeitsprung, Teleport oder geänderter Einstellung folgt die ganze Karte in 4 Frames (`skyWhole`).
    - Weil die Karte alle Richtungen enthält, stehen die Wolken auch in Spiegelungen und Sonnenstrahlen richtig, auch die außerhalb des Bildes. Zugriff immer über `skyAt`.
    - Auslassen spart nur Zeit, wenn ganze 8×8-Blöcke ausfallen (SIMD-Breite). Ein Muster aus einzelnen Texeln kostet so viel wie alles.
  - **Wolkenschatten** (`cloudShadeMap`, 128², liegt in der Wolkenbasis und wandert mit der Kamera): dunkelt die direkte Sonne ab, Stärke `cloudShadows`. Aus im Nether und End.
- **Nachthimmel** (25.12.): Sterne in echter Größenverteilung, Milchstraße, Mondphasen (`moonPhase`). Regler `stars` (0–2).
- **Nordlicht**: nachts über kalten Biomen (Grundtemperatur unter `Atmosphere.AURORA_TEMPERATURE`), blendet in 6 s ein. Regler `aurora` (0–2), Schalter `auroraEverywhere`.
- **Regenbogen**: nach dem Regen, solange der Boden noch frisch nass ist (`RainPuddles.rainbow`), gegenüber der Sonne. Regler `rainbow` (0–1,5).
- **Nether und End** (25.12.): `worldKind` schaltet Sonne, Wolken, Cirrus und Wolkenschatten ab. Nether: Dunst in der Nebelfarbe des Bioms. End: dunkler Himmel mit Sternen. Vorher lief dort die Oberwelt-Beleuchtung.
- **Dunst am Weltrand** (`hazeColor`, `hazeEnd`): Vanilla malte einen blauen Nebel in den Farbpuffer, der als blaue Wand vor dem Horizont stand. `FogRendererMixin` schiebt ihn weg, der Shader blendet das Gelände in das, was dahinter liegt: Himmel oder Meer.
- **Meer hinter dem Weltrand** (25.12., `pastTheEdge` und `openSea` in `Shaders.metal`): Endet die geladene Welt im offenen Meer, geht das Meer bis zum Horizont weiter. Früher war dort ein leerer heller Streifen.
  - `WaterMap.rim` misst auf der CPU für 32 Richtungen, wie viel Meer am Rand liegt. Das Fenster ist rund 50° breit und Änderungen blenden über etwa eine Sekunde ein. Eine Abfrage pro Pixel gab harte senkrechte Stufen, und eine kleine Insel am Rand stand vor einer weißen Dunstsäule.
  - `openSea` ist auch die Schattierung für Wasser jenseits der Wasserdistanz. Sie muss zum vollen Wassermodell passen: gleicher Wassertyp (`rimType`), gleicher Schaum, gleiche Wellengewichte. Sonst steht ein Farbring um den Spieler.
  - Fernes, raues Wasser spiegelt flach gesehen viel weniger als glattes (mittleres Fresnel nach Bruneton u. a. 2010). Ohne das war der Streifen am Horizont fast weiß.
  - Eine gedrehte, gestreckte zweite Kopie der Wellen verdeckt ab 120 Blöcken das 256-Block-Raster.
- Sonnenstrahlen (`rayPass`) und Lens-Glare: Glare erscheint nur, wenn die Sonne wirklich sichtbar ist. Die Sichtbarkeit wird im Alpha-Kanal von `rayPass` über offenen Himmel gemessen. Ein Berg oder Block vor der Sonne blendet also nicht. Das wollte der Nutzer so.
- Block- und Himmelslicht kommen aus dem Voxel-Volumen. Block-Änderungen laden nur die betroffene Region neu (Fackel, TNT-Krater), kein kompletter Neuaufbau.
- AO/GI/Schatten laufen in halber Auflösung (`probePass`) mit tiefenbewusstem Upsample. Qualitätsstufen: AO 4/6/9 Strahlen, Schatten 32/48/64 Schritte.
- Keine zeitliche Akkumulation. Schatten und AO sind ein Sample pro Pixel.

### Look-Abgleich mit Complementary (25.09.)

Nutzer: „Complementary ist viel realistischer und stimmiger, meins zu übersättigt.“ Geändert, nicht zurückdrehen ohne Auftrag:

- **Tonemap** (`composite`): ACES pro Kanal zog die Farben in den Mitteltönen auseinander (Akazie neon, Eiche orange). Jetzt 85 % luminanzbasiert (Farbton bleibt, Kanal über 1 wird Richtung Weiß gezogen), 15 % pro Kanal; helle Flächen entsättigen leicht (`smoothstep(0,45, 1, luma) · 0,3`). Sättigung danach `u.saturation · 0,92` (vorher · 1,18). Split-Toning fast neutral (Lichter 1,01/1,00/0,99). Presets: Standard-Sättigung 1,04, HIGH 1,07 / Exposure 1,08 / Bloom 1,15, ULTRA Exposure 1,05, God Rays 1,2, Glare 1,1, Vignette 0,2.
- **Sonnenfarbe**: `sunColorFor` erreicht ab ~25° Sonnenhöhe ein leicht warmes Weiß (1,03/0,96/0,85; `saturate(elev · 2,4)`, vorher 1,5). Bei `time set day` (28°) war das Licht orange, weißer Quarz pfirsich; ganz neutral (1,00/0,98/0,95) wirkten Sand und Wege grau. Wolken, `sunHue` und `lightScene` nutzen dieselbe Rampe.
- **Gegenlicht**: Sonnenstrahlen im `composite` quadriert (`rayTap.r² · 0,6`), sonst lag ein milchiger Schleier über allem um die Sonne. Glare-Halo 0,20 statt 0,55, Bloom-Anteil 0,30 statt 0,45.
- **Schatten sichtbar** (zweiter Abgleich 25.09.): Nutzer: „Bilder, auf denen Schatten überhaupt nicht zu sehen sind“, dazu Akazienzäune mit Fackeln im Savannendorf, die orange glühten. Ursachen waren nicht der Himmelsanteil, sondern:
  - **Fackellicht am Tag**: `blockLight` lief tagsüber mit voller Stärke. Jetzt `torchDay = 1 − 0,88 · day · smoothstep(0,25, 0,85, skyVis) · (1 − 0,6 · Regen)`: draußen am Tag nur ein Rest, drinnen und nachts volle Stärke.
  - **GI-Bounce**: `traceAoGi` wertete jede Fläche mit Himmelslicht als sonnenbeschienen (`prev.b²`). Jetzt ein kurzer Marsch (6 Schritte) vom Luftvoxel vor dem Treffer Richtung Sonne (`sunVis`); Fackelanteil dort ebenfalls mit `torchDay`. Dachunterseiten und Schatten neben Wänden bleiben dadurch dunkel.
  - Bilanz danach: direkte Sonne ×1,5, Himmelsanteil `(0,30 + 0,24 · day)` (vorher 0,28 + 0,20). Gemessen gegen Complementary: Schattenflächen gleich hell (Cobble-Seite 47 vs. 44, Akazienpfosten 56 vs. 54), sonnige Wege etwas dunkler (166 vs. 195).
  - Lab-Szenen ohne `#puddles-reset` nach einem Regen-Lauf zeigen nassen Boden (grau, spiegelnd); für Vergleiche immer `weather clear` + `#puddles-reset` voranstellen. Der Film am Savannenstrand ist Surf-Auflaufen, kein Fehler. **Laub** lässt Sonnenlicht durch (`lightScene` nach `lit`, Material 96 und grünliche Albedo): Wald gegen die Sonne war fast schwarz.
- **Regen**: direkte Sonne ×0,10 (vorher 0,30), Himmelslicht ×(1 + 1,5·Regen), grauer Dunst mit der Distanz (`rainFog`, 70 Blöcke), Wolken dunkler/grauer, Sonnenscheibe ×0,02, keine Sonnenstrahlen/Glare. Nasses Laub spiegelt nur zu 25 % (`filmGloss`), sonst wirkte ein Wald im Regen grauweiß.
- **Himmel**: klarer Himmel 38 % Richtung Grau (`skyRadiance`, `mix(luma, col, 0,62)`; vorher 20 %). Das färbt auch das Himmelslicht in jedem Schatten weniger blau.
- **Fotografische Farbe** (25.09., nach Referenzfotos des Nutzers: Wald mit Sonnenstrahlen, Dschungel, Stadtstraße mit Pfützen, Cyberpunk-Regen): Nutzer: „bei meinem Shader ist alles so maßlos übersättigt.“ Selbst Complementarys Sättigung ist ihm zu viel. Im `composite` nach dem Gamma:
  - Sättigung fällt zu den Schatten hin (`shadeSat` 0,50 bei Luma 0,06 bis 0,84 ab Luma 0,50).
  - Starke Farben werden stärker gestaucht als schwache (`1 / (1 + 1,1 · chroma)`).
  - Reines Grün kippt Richtung Oliv (Rot 22 % Richtung Grün, Grün −5 %).
  - Split-Toning fast neutral: Schatten 0,990/0,995/1,010 (vorher blau 0,965/0,985/1,045), Lichter leicht warm 1,018/1,000/0,978.
  - Gemessen (Colorfulness nach Hasler/Süsstrunk, HIGH): village_street 50 → 27 (Complementary 45), forest 36 → 20 (39), savanna_village 42 → 25 (60). Mittlere Sättigung in dunklen Bereichen 0,34–0,55 → 0,20–0,36.

### Color Grading und Looks (25.09.)

Nutzer: „Mod viel zu entsättigt, soll besser aussehen als Complementary. Nicht hardcore gesättigt, schön und stimmig, nicht trist.“ Die Schritte aus „Fotografische Farbe“ sind dadurch ersetzt:

- `composite`: nach dem Gamma eine mildere Basis (die Kantenglättung läuft seit 25.12. danach als eigener Pass `smoothEdges`) (`shadeSat` 0,82 → 1,0 bis Luma 0,30, `1 / (1 + 0,25 · chroma)`, `u.saturation`, Grün 10 % Richtung Oliv), dann `gradeColour`. Das alte S-Kurven- und Split-Toning-Stück ist raus.
- `gradeColour` (vor `composite` in `Shaders.metal`), Reihenfolge: Weißabgleich (Luminanz bleibt), Blacks, Mitteltöne (`pow(l, 2^(−0,75·mid))`), Kontrast um 0,42, Highlights, Sättigung + Vibrance, Split-Toning (Offsets ohne Luminanz, Gewicht Schatten `(1−l)²`, Licht `smoothstep(0,3, 1, l)`), am Ende `mix` mit dem ungegradeten Bild nach `gradeAmount`.
- Looks in `ColorGrade.java`: Natural (Standard), Golden Hour, Cinematic, Nordic, Resident Evil, Cyberpunk, Custom. Custom hat eigene Werte (`gradeCustom`, JSON-Schlüssel `ColorGrade.KEYS`). Jeder Regler im Tab Grade kopiert erst den aktuellen Look nach Custom und schaltet auf Custom. Presets LOW–ULTRA ändern Look und Ray Tracing nicht; `saturation` steht jetzt bei 1,0.
- Geprüft 25.09. (HIGH, Natural). Colorfulness villa_pool / village_street / savanna_village / forest: 41 / 51 / 46 / 38. Complementary 22 / 45 / 61 / 40, altes M3 25 / 28 / 25 / 21. Helligkeit unverändert. Alle sechs Looks im Lab angesehen: klar unterscheidbar, keiner düster.
- Metal-Quelltext ohne Spiel prüfen: ein Swift-Skript mit `MTLCreateSystemDefaultDevice().makeLibrary(source:)`. Der Offline-Compiler `xcrun metal` fehlt (Metal Toolchain nicht installiert).

## Tiefenschärfe, Blitze, Explosionen, Lampen (26.12.)

Wunsch des Nutzers: „mach gern noch tiefenschärfe ins modpack“, „blitze dass die realistisch sind. und die explosionen auch“.

- **Tiefenschärfe** (Tab Grade → Depth of Field): `dof` 1 entspricht einem Vollformat-Objektiv mit dem gleichen Bildwinkel, `dofAperture` ist die Blendenzahl, `dofFocus` 0 folgt dem Fadenkreuz. `dofBlades` macht helle Punkte eckig, `dofSamples` füllt weite Unschärfe ohne Rauschen (Fotos 300). HIGH/ULTRA 2,0, LOW/MEDIUM aus. Kosten etwa 1,7 ms GPU (HIGH, 2560×1440).
  - Grenze: Ein sehr naher unscharfer Gegenstand vor scharfem Hintergrund behält eine harte Kante.
- **Blitze** (`LightningFx.java`, Regler im Tab Sky): Kanal mit Ästen nach unten, zwei bis fünf Hauptentladungen. Das Licht trifft Land, Wolken und Regen. Fernblitze (`lightningFar`) leuchten in den Wolken. Minecrafts Option `hideLightningFlashes` schaltet auf eine weiche Variante ohne grelles Aufblitzen.
- **Explosionen** (`ExplosionFx.java`; Kernel `blastField`, `blastShade`, `blastMarch`, `blastOver`): Teile auf festen Bahnen, daraus ein Volumen je Explosion, höchstens vier zugleich. Gleiches Alter gibt immer das gleiche Bild. Im Wasser entsteht eine Dampfsäule statt Feuer. Ist die Kamera unter Wasser, dämpft `blastOver` das Bild mit `underwaterMedium`.
- **Lampen**: Material im Voxelgitter 144 + Lichtstärke (145–159). `lampEmission` gibt ihnen Eigenlicht, `mirroredLamps` und `traceReflection` zeigen sie in Pfützen und Wasser. `lampGlow` ist der Schein in Dunst und Regen. Alles gilt nur im Voxel-Volumen (±96 Blöcke waagerecht, ±64 senkrecht). Kosten nicht messbar.
- **Regendunst**: `rainHaze` (Tab Blocks → Rain).

### Fotos für die README

- Bilder: `docs/images/photos/` (2400×1600). Volle Größe (3840×2560), Szenenliste, Skripte und Quellen des Weltgenerators: `lab-instance/photos/` und `lab-instance/photos/src/` (nicht im Git). Die Pfade in den Skripten zeigen noch auf den alten Scratchpad und müssen vor einem neuen Lauf angepasst werden.
- Vorgabe des Nutzers: normales Sichtfeld wie bei einer Vollformat-Kamera, echte Szenen. Also 3:2 und 35–85 mm.
- Welten: `foto` (gebaut: Schlucht, Brücke, Stadt, Leuchtturm, Bergsee), `photo` und `photo_meer` (normale Welten).
- Pseudo-Befehle: `#lens <mm>` (gilt nur für die Szene), `#blast x y z Stärke Alter`, `#bolt x y z Alter Seed [cloud]`. `#set` gilt bis zum Ende des Laufs.
- `tp` setzt im Zuschauermodus die Füße, das Auge liegt 1,62 höher.
- Ein Regenbogen braucht nasse Luft: `weather clear` direkt nach einem Gewitter und `puddleForce=-1`.
- Die Sonne läuft genau von Ost nach West. Wände nach Norden und Süden bekommen nie Licht von vorn.
- Die Größe des versteckten Clients kommt aus `overrideWidth`/`overrideHeight` in der Lab-`options.txt`.

## Schatten

Drei Quellen, im Shader kombiniert:

1. **Terrain und Blöcke**: `traceSun` läuft Voxel-Grenze für Voxel-Grenze (DDA) durch das Volumen Richtung Sonne. Transmission multipliziert sich über `1 − Opazität`. Laub lässt etwas Licht durch.
2. **Pflanzen** (Gras, Blumen, Rosen, Crops, Setzlinge): Das alte Verfahren mit zwei diagonalen Ebenen sah bei Rosen falsch aus. Jetzt gilt: `PlantModels` gibt jedem Pflanzen-BlockState eine ID (12 Bit). Das Pflanzen-Volumen speichert ID und den Vanilla-Versatz (`getOffset`). Der Shader (`plantModelBlocks`) schneidet den Sonnenstrahl mit den **echten gebackenen Quads** und prüft das Alpha im Block-Atlas. So wirft eine Rose den Schatten ihrer Blüte und ihres Stängels. Modelle mit mehr als 32 Quads fallen auf die Ebenen-Näherung zurück (`rayHitsPlantPlane`, Transmission 0,42 pro Ebene). In der Empfängerzelle gilt ein Mindestabstand von 0,12, gegen Shadow Acne.
3. **Entities** (Mobs, Spieler, gedroppte Items): `SunShadowMap` rendert die Entities mit Minecrafts eigenem Entity-Renderer in eine orthografische 1024²-Tiefenkarte aus Sonnensicht, Radius 24 Blöcke. Wichtig: das Shadow-Target muss direkt vor `buffers.endBatch()` erneut gebunden werden, sonst bleibt die Karte leer. `EntityShadows` liefert zusätzlich Ellipsoide als Fallback (max. 16). Der Shader nimmt `min(Karte, Ellipsoid)`. Laut Nutzer sehen die Schatten von Items am Boden gut aus. **Nicht anfassen**, außer der Nutzer fragt.

Setting `meshShadows` schaltet die Entity-Karte. `shadows` ist die Stärke, `shadowQuality` die Schrittzahl.

**Weiche Schatten und Performance (25.09.)**, Tab Light > Shadows:

- `traceSun` gibt die Entfernung zum ersten Blocker zurück (`blocker`, 0 = keiner). `probePass` schreibt `probeA = (Schatten, AO, View-Tiefe, Blocker)`, `probeB = (Bounce RGB, Flächen-ID 0–5 nach Normalenachse, 6 Pflanzen)`.
- Neuer Kernel `probeFilter` (PCSS): Blocker-Suche, dann 16er-Poisson-Disk (IGN-gedreht) mit Radius `Blocker · tanCone / pixelWorld`, `tanCone = 0,004 + 0,06 · softness`. Nachbarn zählen nur auf gleicher Ebene (Tiefe aus lokaler Steigung) und gleicher Flächen-ID. Läuft nur bei `shadowSoftness > 0,01` oder Ray Tracing; Ziel `gProbeFA/FB`, `lightScene` bindet sie dann an 6/7.
- Settings: `shadowSoftness` (0,5), `shadowDistance` (128, LOW 64; darüber blendet der Voxel-Schatten aus), `lightResolution` (Quarter/Half/Full, Standard Half; Probe-Größe = Lit-Größe / Teiler).

## Ray Tracing (25.09., Standard aus)

- Tab Light > Ray Tracing: `rayTracing` (aus), `rtGi` (Stärke indirektes Licht), `rtRays` (2/4/8), `rtDistance` (Reichweite in Blöcken, 24), `rtReflections`.
- `probePass` nutzt bei RT `traceRtGi` statt `traceAoGi`: DDA-Voxelmarsch (`rtMarch`, bis 160 Schritte), kosinusgewichtet und stratifiziert. Seed = Interleaved Gradient Noise pro Probe. Ein Seed pro 1/16-Block-Texel gab ganzen Texeln dieselben Strahlen: braune Flecken auf dem Quarzboden, die `probeFilter` nicht wegmitteln konnte. Bounce in `lightScene` ×`rtGi`·0,6 (bei 1,0 glühten Akazienpfosten im Schatten orange). Ergebnis: Himmelssichtbarkeit (AO) und Bounce. Albedo am Treffer aus dem Bild, wenn auf dem Schirm sichtbar, sonst `rtMaterialAlbedo`; Sonne am Treffer per kurzem Marsch. `probeFilter` entrauscht (5×5, Abstand 2 Probes).
- RT-Spiegelungen für Voxel-Material 112 (poliert: Quarz, polished_*, Concrete, Glazed Terracotta, Obsidian) und 120 (Metall: Eisen, Gold, Netherite, Diamant, Smaragd, Kupfer). Reihenfolge: SSR, dann `traceReflection` im Voxel-Volumen, dann Himmel; Sonnenglanz per Beckmann.
- Gemessen 25.09. (HIGH, fps villa_pool / village_street / savanna_village / forest): RT aus 36 / 41 / 35 / 42, RT an (4 Strahlen) 27 / 39 / 31 / 35, ohne Spiegelungen 33 / 38 / 35 / 36, 2 Strahlen 34 / 43 / 32 / 41. Spiegelungen kosten dort, wo viel Quarz/Concrete im Bild ist. Die Messwerte schwanken um ±3 fps.
- `probeFilter` allein (RT aus, Softness 0,5) kostet gegenüber dem alten HIGH-Lauf 2–5 fps.

Offen: Beine von Kühen im Bodenschatten sind visuell noch nicht klar bestätigt.

## Block-Relief (Regen-Update, Schritt 1)

Ziel des Regen-Updates: Steinböden sollen nass werden und in den Fugen Wasser sammeln. Schritt 1 gibt Blöcken eine echte, geschnitzte Oberfläche. Die Fugen braucht Schritt 2.

- **Mesh** (`BlockRelief.java`, Fabric Model API): Volle Blöcke bekommen pro geschnitzter Fläche ein Gitter (16×16, Sand 12×12). Die Vertices sinken um die Höhenkarte in den Block, Steinoberkanten bleiben auf der Blockfläche. Kollision und Verdeckung bleiben ein voller Würfel. Treppen, Stufen und Mauern bleiben flach.
- **Kanten ohne Füllstreifen**: Ein Vertex auf einer Blockkante gehört allen Flächen dort, auch denen der Nachbarn. Jede Fläche rechnet ihn gleich aus der Position: Summe der Senkungen aller geschnitzten, sichtbaren Flächen durch den Punkt. Er bleibt auf der Blockgrenze (gepinnt), wenn dort eine flache Fläche sichtbar ist, eine verdeckte Fläche an einen Block anderer Familie grenzt oder die berührenden Blöcke derselben Familie unterschiedliche Flächen zeigen. Familie: gleiche Höhenkarte in gleicher Ausrichtung (Cobble inkl. Mossy, Stone Bricks inkl. Varianten, Sand; sonst pro Textur und UV). Die Texturkoordinaten kommen aus dem Gitterparameter, nie aus der verschobenen Position, deshalb gibt es keine Verzerrung. Der erste Ansatz mit Fasenstreifen verzerrte die Textur an den Kanten.
- **Zufällig gedrehte Blöcke** (`Model.turned`, der Feldweg): Nachbarn haben dort verschiedene Höhen, deshalb nimmt jede Kante den Mittelwert (`sharedHeight`). `Model.wrap` erkennt solche Blöcke, indem es das Modell mit 24 Seeds abfragt. Kleine Seeds liefern beim ersten Zug alle dieselbe Variante. Auf 1.21.4 fiel das nicht auf, weil dort jede Fläche des Vergleichsblocks neu zog. Seit 26.x kommt der ganze Block aus einem Zug: Der Weg galt als nicht gedreht und bekam Löcher an den Kanten (weiße Splitter, schwarze Striche; behoben in 1.1.1). Die Seeds sind auf 26.x deshalb über alle Bits gestreut.
- **Blöcke**: Cobblestone (Karte `cobble_height.bin` aus `gen_cobble_height.py`), Stone Bricks, Bricks-Gruppe (Ziegel, Tiefenschiefer-Ziegel/-Fliesen, Schwarzstein-, Endstein-, Schlamm-, Netherziegel), Holz (alle Bretter, Stämme, Holz, Stems/Hyphae), Feldweg (nur oben), Sand und roter Sand (nur oben). Stein, Erde und Gras nicht: Ihre Texturen sind zufällig gedreht, dann passen die Fugen an Blockgrenzen nicht.
- **Höhenkarten**: `scripts/gen_relief_maps.py` schreibt `assets/m3render/relief/<textur>.bin` (64×64 Bytes, 255 = Oberfläche). Modi: `mortar` (Fugen aus dunklen Texeln, Fase), `boards` (Fugenreihe alle 4 Texel plus Brett-/Ziegelenden, für Bretter und Ziegel), `luma` (Rinde, Feldweg). `--preview x.png` zeigt Textur, Höhe und Schattierung. Fehlt eine Karte, bleibt die Fläche flach.
- **Sand**: prozedurale Dünen in Weltkoordinaten, Kämme quer zur Windrichtung (`windFrom`), flache Luvseite, steile Leeseite, dazu Rippel. Nur Absenkung. Die Senkung wird bilinear über die vier Flächenecken ausgeblendet (gepinnte Ecke = 0), also fällt sie am Rand der Sandfläche über einen Block auf null.
- **Einstellungen**: Tab **Blocks**. Cobblestone (`stoneRelief`), Stone Bricks, Bricks, Wood, Dirt Path (je 0–2 Texel), Dune Height (0–0,5 Block), Dune Size (4–32), Ripples (0–1). Eine Änderung baut die Chunks neu, sobald das Menü zu ist (`BlockRelief.tick`).
- **Voxel-Material**: 32 Cobblestone (auch Stufen, Treppen, Mauern), 40 andere geschnitzte Blöcke, 48 Sand.
- **Shader** (`carvedSurface`): Für AO, Sonnenschatten und Deshade wird die Normale auf die Blockachse gesetzt. Der Strahlstart liegt auf der Blockfläche statt in der abgesenkten Mulde, sonst werfen die vollen Nachbarwürfel im Volumen falsche Schatten (zackige Streifen auf Dünen). Die Schattierung nutzt die Geometrienormale: bei Fugen bis 1/32–1/10 Block Pixelgröße, bei Dünen bis 0,25–0,6. Nur Cobblestone hat zusätzlich Selbstschatten und Hohlraum-AO aus `cobbleRelief`.
- Prüfung: Lab-Stationen `cobble` (Alias `stein`, `cobblestone`) und `relief` (Alias `sand`, beide: `blocks_relief`). `relief` baut eine Steinplattform auf y 93–94 bei x −327..−303, z 535..551, über dem See. Unten im Wasser lief sonst Wasser ins Testfeld. Debug-Bild `27_stone` wie bisher. Vergleich: `--set stoneRelief=0`, `--set sandDunes=0.5 --set sandDuneSize=6`.

## Regen, Nässe, Pfützen (Regen-Update, Schritt 2)

- **Modell** (`RainPuddles.java`, Kernel `puddleUpdate` in `Shaders.metal`): pro Weltspalte eine Zelle im GPU-Puffer (1024², toroidal wie die WaterMap, 16 Byte: `level`, `film`, `sun`, `tag`). `level` ist die Wasserhöhe relativ zur Blockoberkante in Blöcken, −0,10 = trocken. Simuliert werden 512×512 Spalten um die Kamera, einmal pro echtem Frame (`copyColor`). Uhr: Spielzeit (`getGameTime`), Pause hält an. Neue Spalten starten mit dem CPU-Wert für offenen Boden.
- **Füllen**: Regen treibt `level` exponentiell zum Maximum (0,035 bei Puddles = 1, Gewitter +0,01), Zeitkonstante 80 s / Fill Speed. Nach 1 min stehen Fugen (Tiefe bis 1/16) halb voll, Flächen noch trocken; nach 5 min steht Wasser auf ~⅓ der Flachen. Film (Oberflächennässe) in ~6 s.
- **Wo Wasser steht**: `water = level − basin − soak + below`. `below` = Tiefe unter der Blockoberkante (nur geschnitzte Blöcke, max 0,065). `puddleBasin` = Rauschen `max((n − 0,32)·0,325, −0,06)` (n: Mittel 0,50, σ 0,12; keine Kappung nahe 0, sonst flutet eine ganze Senke auf einmal), Größe per Puddle Size; in Fugen zählt es nur zu 30 %, damit Fugen nach 1 min überall Wasser haben. Tiefstes ~1 % der Flächen hat nach 1 min kleine Pfützen, ~30 % nach 5 min. Erde/Gras `soak` 0,022 (Pfützen nur in tiefen Senken, schlammig), Holz 0,004. Kein Stehwasser auf Sand, Kies, Laub, Teppich, Pflanzen. Schnee/Eis bleiben trocken.
- **Wo Regen hinkommt**: Regenkarte aus dem WaterMap-Scan (R16Uint: Y+129 des obersten MOTION_BLOCKING-Blocks, Bits 12–13 Niederschlag des Bioms: 0 nichts, 1 Regen, 2 Schnee). Nur die Oberseite des obersten Blocks wird nass, unter Dach/Blättern bleibt es trocken. Wände werden nass (Film ×0,55), wenn vor ihnen offener Himmel ist. Wüste/Schnee-Biome: keine Pfützen.
- **Trocknen** (ohne Regen): `level` sinkt um (1e−5 + 1,5e−5·Tag + 5e−5·Sonne)·Drying Speed pro Sekunde. Sonne pro Spalte per Strahl durchs Voxel-Volumen (jede Spalte alle 8 Frames). Volle Sonne: große Pfützen schrumpfen vom Rand und sind nach ~10 min weg, Fugen deutlich später. Schatten ~30 min, nachts langsamer. Film: ~8 min Sonne, ~40 min Schatten; am Pfützenrand bleibt es feucht. Lab (vor dem Halbieren): nach 3 min Sonne war der Boden trocken und nur noch eine Pfütze übrig, dem Nutzer zu schnell gedacht.
- **Shading** (`lightScene`): nasse Albedo dunkler (Stein 0,62, Holz 0,55, Erde/Pfad 0,5) und satter, unter Wasser ×0,85, auf Erde/Pfad Schlammton. Pfütze: flache Wasseroberfläche, Fresnel (n = 1,333), Himmel + Bildschirm-Himmel + SSR (bis 96 Blöcke), scharfer Sonnenglanz, bei Regen Tropfenringe (`rainRipples`). Film: raue Spiegelung über `shadeNormal` (Relief glänzt), breiter Glanz. Die alte Pauschal-Nässe bei Regen (`u.rain·skyVis`) ist raus.
- **Materialien** (Voxel-Alpha): 42 Holz, 44 Feldweg (Oberkante 15/16), 80 Erde/Gras, 88 Kies/Seelensand, 96 Laub/Teppich/Wolle, 104 Schnee/Eis, 112 poliert, 120 Metall (beide für RT-Spiegelungen). Nicht 56–71 verwenden (Pflanzenbereich).
- **Einstellungen**: Tab Blocks, Abschnitt Rain: Puddles (0–2), Puddle Size (2–16), Fill Speed, Drying Speed (0,25–4), Wetness (0–1). `puddleForce` (0..1, −1 aus) nur für Tests, wird nicht gespeichert.
- **Parameter** 445–457 (`RainPuddles.fill`), `kParamCount` 480. Rain-Map Textur 14, Puffer 2.
- **Regen erreicht**: Spalte unbekannt (`rainColumnAt` = 0, Chunk noch nicht gescannt) zählt nur bei `skyVis > 0,95` als offen, sonst stand ein neues Dach im Regen. Außerhalb des Voxel-Volumens (Material unbekannt) nur Film, kein Stehwasser (sonst Pfützen auf fernen Baumkronen und Gras).
- **Nasser Boden nach dem Start** (behoben): Wurde die Welt mit Regen gespeichert, blieb der Boden im ersten Lab-Lauf trotz `#puddles-reset` nass. Ob etwas nass sein kann, folgt jetzt dem simulierten Höchststand (`wettestLevel`/`wettestFilm`) statt einer geschätzten Uhrzeit. Der Wegwerf-Lauf in `run_benchmark.sh` wärmt weiter Chunks und Varianten auf.
- **Offen**: Nutzer meldet „nasser Boden durch Häuser sichtbar“. Im Lab (`house_out`, `house_in`, geschlossene Hütte westlich des Plots, mit `--set puddleForce=1`) nicht reproduziert: Innenboden bleibt trocken, verdeckter Boden bleibt verdeckt. Nutzer um F8-Dump/Screenshot der Stelle bitten.
- **Regentropfen** (`rainDropCover`/`rainDropColour` in `Shaders.metal`, am Ende von `lightScene` und im Himmelszweig): sechs Zylinder um die Kamera (0,9–15 Blöcke), Streifen fallen ~10 Blöcke/s, neigen sich mit dem Wind, nur vor der Szene und wo Regen die Spalte erreicht (Regenkarte, Biom mit Regen). Die Zylinder sind entlang der Fallrichtung geschert. Die Neigung nie aus der absoluten Höhe rechnen: Auf hohen Bergen bog das die Tropfen zu Bögen (25.12. behoben). Farbe: Linse, die etwas Himmelslicht sammelt, mit Wassertönung. Vanilla-Regenstreifen und Regen-Splash-Partikel sind aus (`WeatherEffectRendererMixin` leert die Regenliste, `ParticleEngineMixin` blockt `ParticleTypes.RAIN`), Schnee bleibt Vanilla. Grund: Vanilla-Streifen landeten im Albedo-Puffer und wurden als dunkelblaue Linien/Punkte beleuchtet. Tab Blocks, Abschnitt Raindrops: Vanilla Rain (Toggle), Drops, Drop Length, Drop Visibility, Drop Water Tint.
- **Prüfung**: Station `puddles` (Draufsicht aus Augenhöhe, Cobble- und Steinziegelboden, Dach aus Stufen) mit `--set puddleForce=0.45` (Fugen) oder `1` (groß). Echtzeit: Alias `regen` = `rain_0s`, `rain_1min`, `rain_5min`, `sun_3min` (~11 min, Pseudo-Befehl `#puddles-reset`). Debug-Bild `28_puddles`: R = Stehwasser, G = Film, B = Regen erreicht die Fläche.

## Wasser

### Gewässerklassen (`WaterMap`)

`WaterMap` scannt alle Wasseroberflächen im Umkreis von 32 Chunks über die Heightmap `MOTION_BLOCKING`. Die Karte ist 1024² und toroidal nach Weltposition adressiert. Pro Spalte gibt es 4 × 16 Bit (RGBA16Uint):

- R: Oberfläche Y + 129 (9 Bit, 0 = kein Wasser), Höhe in 1/15 Block (4 Bit), Flags für fallend (Bit 13), fließend (Bit 14) und Einlauf vorhanden (Bit 15)
- G: Tiefe (8 Bit), log2(Fläche) × 16
- B: Strömungsrichtung (zwei signed Bytes)
- A: optischer Typ (4 Bit), Klasse (Bits 4–5 plus Bit 14), Einlauf-Distanz in Viertelblöcken (Bits 6–13)

Klassen: 0 Brunnen, 1 Teich, 2 See, 3 Ozean, 4 Pool. Regeln in `classifyAndPack`, Reihenfolge zählt:

1. Fallendes Wasser: Brunnen.
2. Wasser neben dem Meer und auf Meereshöhe (Küstenabstand ≤ 6): Ozean. Grund: an Küsten sollen keine Teich-Streifen entstehen. Wunsch des Nutzers.
3. Geschlossen, Fläche ≤ 64, mit Wasser, das hineinfällt: Brunnen.
4. Pool: flach und füllt sein Rechteck. Bis 16 Spalten exakt, darüber ≥ 92 %.
5. Großer oder offener Körper, überwiegend im Ozean-Biom: Ozean (nicht in Flussbiomen).
6. Fläche ≤ 24: Brunnen. Fläche ≤ 600: Teich. Sonst: See.

**Geschütztes Meer** (`WaterMap.markShelter`, 25.09.): Anteil Meer im 17×17-Quadrat um jede Meeresspalte, `smoothstep(0,25, 0,7)`. Steht im Größen-Byte der WaterMap (für das Meer sonst ungenutzt) und skaliert die rohe Dünung. Shader (`WaterColumn.shelter`): kurze Kaskade ×(0,2…1), Schaumkronen und Brandungsschaum ×shelter². Surf-Sets nur bei shelter > 0,5. Grund: Kanäle und Teiche im Dorf am Meer liefen als Ozean (Küstenregel) mit Schaumkronen und brechenden Surf-Sets.

**Surf nur auf dem offenen Meer** (`WaterMap.openSea`, 25.09.): Surf-Sets und Swash laufen nur auf einem Körper, der selbst Meer ist (`ocean[id]`, nicht per Küsten- oder Biom-Regel angeschlossen) und über mindestens 20 % des Rands der geladenen Fläche ins Ungeladene läuft (`OPEN_SEA_SHARE`, mindestens 64 Spalten). Gemessen an der Tour: Savanne 1575 und Villa 934 von 1728 Randspalten; das Binnenmeer beim Dorf (-3456 / -991, Ozean-Biom, 34 710 Spalten) nur 107, also kein Surf. Dorfkanäle (angeschlossenes Wasser) haben nie Surf. Land, das nur so ein Wasser erreicht, bekommt im Swell-Blau -16; `swashAt` überspringt es (unter -8). Schwellwerte, Grund: Inkreisradius trennt nicht (Dorf 71, Ozeane 84–98 wegen Inseln).

**Wasser unter Dächern** (`scanChunk`): Unter einem Dach (Balkon, Obergeschoss mit Glaswand, Brücke) sucht der Scan bis 16 Blöcke tiefer weiter; Wasser zählt, wenn direkt darüber Luft ist. Natürlicher Boden (Erde, Stein, Sand, Terrakotta, Kies, Schnee, Eis) beendet die Suche sofort. Vorher zerfiel ein Pool unter einem auskragenden Obergeschoss in zwei Teiche (trübes, schwarzes Wasser statt klar).

Optische Typen (`WaterOptics`): klar, Ozean, kalter Ozean, See, Fluss, Teich, Sumpf, Mangrove. Pools und Brunnen sind immer klar. Das Modell: Absorption von reinem Wasser plus Algen, gelöster Farbstoff und Sediment. Tiefes Wasser hat die Farbe `R = 0.33·bb/(a+bb)`.

### Ozean-Wellen (Wind)

- FFT nach Tessendorf mit 3 Kaskaden (256, 48 und 9 Blöcke). `OceanSpectrum.build(wind, travelAngle, heightBlocks)` erzeugt ein JONSWAP-Spektrum.
- **Wave Height** (`oceanHeight`, 0–2 Blöcke) ist die signifikante Wellenhöhe Hs = 4σ. Die Dünungs-Kaskaden 0 und 1 werden auf genau diese Höhe skaliert. Der Faktor steht im letzten Float des Spektrums (`swellScale`). Seen teilen ihn wieder heraus.
- Die Peak-Wellenlänge ist auf das 12- bis 20-fache der Höhe begrenzt. Bei 2 Blöcken wären sonst alle Wellen gefaltet, und bei starkem Wind stünde nur flache, lange Dünung.
- Wind (m/s) und Wind From (Kompassgrad, 0 = Norden) formen das Spektrum. Sie gelten nur für Ozean und See.
- **Echte 3D-Verschiebung** (neu am 25.12.): `oceanColumns` liefert je Kaskade Verschiebung, Höhe und Schaum in `gOceanField`. `oceanResolve` sucht zu jedem Texel das Wasser, das dorthin gewandert ist, und schreibt ein Höhenfeld: `gOceanWave` (Steigung xy, Varianz z, Schaum w) und `gOceanHeight`, beide mit Mipmaps. So gehören Höhe, Steigung und Schaum zur selben Fläche: Kämme schmal und steil, Täler breit. Vorher kamen die Steigungen vom unverschobenen Wasser, und harte helle Striche lagen auf noch runden Wellen.
- **Marsch**: `marchSea` (in `seaBeam`, `seaTrace`, im Behind-Pass in `lightScene`) läuft mit `seaGapAt` über Dünung plus Brecher, danach Sekanten-Schritte. `surfTopAt` ist die billige Höhenschranke davor. Wellenkämme verdecken Himmel und Strand. Ein Treffer setzt `waveHit` und überschreibt Position, Normale und Himmelsflag. Nach 55–92 % der Wasserdistanz blendet die Verschiebung aus.
- **Aussehen**: `sampleOceanSlant` filtert anisotrop entlang der Blickrichtung (sonst Rauschen am Horizont). `roughFresnel` und `seaMirror` rechnen mit der Varianz der weggefilterten Steigungen, der Spiegel wird fern matter statt weiß. `crestGlow`: Licht durch dünne Kämme, nur gegen die Sonne deutlich. `openSea` ist dieselbe See ohne Grund für die Ferne; beide im Gleichschritt halten.
- **Dünungskarte** (`swell`, R8, 1024²): 0 außerhalb des Meeres, steigt mit der Tiefe (smoothstep 0,5–5 Blöcke), 5×5-Blur. Dadurch werden die Wellen zum Ufer flacher, ohne Stufen.
- **Breaking** (0–2): steuert Choppiness und Schaum der FFT (`OceanStep` in `m3metal.mm`: `choppy`, `foamDecay`, `foamRare`, `foamGain`).
- **Schaumkronen** (neu am 25.12.): Schaum entsteht, wo sich die Fläche faltet (Jacobi-Determinante, `oceanColumns`), und klingt über Sekunden ab. `foamRare` (`whitecapRarity`) legt fest, wie selten das ist; Wind und Breaking bestimmen es. `foamLook` macht daraus Deckung, Helligkeit und Milch (Blasen unter der Oberfläche) aus der Schaumtextur `foamGen`: frisch ein dichter Kern, dann ein Netz mit wachsenden Löchern, zuletzt Fäden. Die Ränder fransen über den Alpha-Kanal (`drift`) aus, sonst liegen die Flecken wie Eier im Meer. Iterationen davor sahen aus wie „zerbrochenes Eis“, dann „Schnee“. Nicht wieder flächig machen. `foamPattern` gilt nur noch für Uferlinie, Einlauf und Strömung.
- **Brandung**: bricht in der Flachwasserzone und lässt Schaum am Strand (FFT-Dünung, ständig).
- **Surf-Sets** (Branch `feature/waves`, 24.09.): seltene Sets langer Wellen, die aufs Ufer laufen, sich aufbauen, einrollen und brechen. Wünsche des Nutzers: nicht zu oft, natürlich, Röhre, Auflaufen auf den Sand, Gischt an harten Kanten, eigene Settings, per Taste auslösbar, Brecher ruhig 4–6 Blöcke hoch, man soll sie sich aufbauen sehen.
  - **Unruhiges Meer beim Nutzer**: Seine Config hatte Wind 20 m/s und Meereshöhe 2,0 (beide Maximum, also Sturm). Die Sets gehen darin unter. Im Menü „Surf“ gibt es dafür **Sea State** (Glassy/Calm/Moderate/Rough/Storm = Wind 2/5/8/13/20, Höhe 0,1/0,35/0,75/1,3/2,0). Über Calm sieht man die Set-Linien klar anrollen, über Moderate kaum.
  - Swell-Textur ist **RGBA16Float** (`WaterMap.packSwell`):
    - R: Dünung.
    - G: auf See die Laufzeit zum Ufer in Sekunden (bis `SURF_REACH` = 20). An Land minus die Blöcke landeinwärts (bis `LAND_FAR` = 100), sodass G an der Wasserlinie durch null geht. `marchSea` und `seaBeam` springen über Land mit diesem Abstand (sonst 0,6-Block-Schritte).
    - B: auf See die Tiefe (9×9 geglättet), an Land die Höhe der Oberseite über dem Meer.
    - A: 0 an Land, auf See 1 + Wandhöhe. Wandhöhe = durchgehend solide Blöcke ab Meereshöhe aufwärts (`face[]`, bis 15), mindestens 1,2, fällt über 4 Blöcke ab, bis 8. **Nicht** die Regen-Oberseite: Dächer und Brücken über dem Strand waren sonst Wände (bleiche Gischtwand über dem Lab-Strand).
  - `WaterMap.mapSurf`:
    - Dijkstra vom Ufer nach außen (8 Nachbarn plus Springerzüge, Kosten = Länge × Langsamkeit aus der Dispersion bei der geglätteten Tiefe und der eingestellten Periode). Die Fronten biegen sich dadurch zum Ufer wie bei Refraktion. Danach ein 3×3-Blur. Periodenwechsel baut Tabelle und Karte neu.
    - Land unter 200 Spalten (`labelLand`, Felsen, Pfeiler) zählt **nicht** als Ufer, sonst laufen Ringwellen auf jeden Felsen zu und am Felsen stehen Wasserstufen.
    - Danach Chamfer-Abstand landeinwärts.
  - Params: 466 `surfHeight` (Brecherhöhe, 0 zwischen den Sets), 467 `surfEvery` (schon mit `Surf.every()` begrenzt), 468 `surfTime`, 469 `surfPeriod`, 470 `surfBreak` (γ), 471 `surfSpread`, 472 `surfWaves`, 473 `surfTrigger` (Sekunden seit Taste K, sonst −1).
  - `Surf.java` hält den Zeitplan auf der CPU (gleicher Hash wie `surfHash`, gleiche Set-Länge und Startformel wie `surfSet`) und die Taste. **Beide Seiten gleich halten.**
  - **Brecher, Neubau vom 25.12.** Die alte Fassung (Höhenfeld plus eine Lippe als Polylinie, `surfAt`, `SurfLip`) ist weg. Jetzt drei Teile:
    - **Querschnitt-Atlas** (`breakerGen`, einmal beim Start, 256×128×64 RGBA16F, Textur 19): elf von Hand gezeichnete Umrisse eines Brechers (`kPlungeShape`, dazu eine schäumende Form) für die Phase q von −1 (Dünung) über 0 (Wand steht), 1 (Lippe schlägt auf, Röhre zu), 1,7 (Röhre fällt ein) bis 3 (niedrige Walze). Inhalt: Abstand zum Wasser und Weißwasser. Längen in Wellenhöhen. `breakerAt` liest ihn, `breakerSqueeze` drückt das Tal über flachem Grund zusammen.
    - **Zustandskarte** (`surfMap`, jedes Bild, nur wenn ein Set nah ist; 1024², 1 Zelle je Block, Texturen 20 und 21): Karte 1 = Brechertyp, Abstand zum Kamm in Wellenhöhen, Höhe, Phase. Karte 2 = Schaumspur, Kabbelwasser an Wänden, Tempo, Wandtreffer.
    - **`breakerLook`** (Pixel): Normale, Sonnenweg durchs Wasser, Himmelsanteil unter der Lippe, Spiegelbild der Welle im Tal, Schaumfäden an der Wand.
  - Zeitplan `surfSet`: Welle k erreicht das Ufer bei local = (k + 0,5)·Tp. Eine Spalte mit Laufzeit T sieht sie bei `surfTime + T`. Ein per Taste ausgelöstes Set steht beim Druck bei T = `kSurfTrigger` (12 s, `Surf.TRIGGER_REACH`) und hat volle Höhe; es hat Vorrang vor dem natürlichen Set.
  - Regeln in `surfMap` (alles wird **am Kamm** der Welle gerechnet, nicht am Pixel, sonst zerreißt der Querschnitt):
    - Kamm finden mit vier Sekanten-Schritten über die Laufzeitkarte. Ein Schritt mit dem örtlichen Tempo landet daneben.
    - Höhen sind **Brecherhöhen**. `surfShoal`: H = hb·clamp((hb/(γh))^¼, 0,75, 3).
    - Phase = Zeit seit dem Brechen, geteilt durch die Fallzeit der Lippe (0,35 + 0,9·√(2hb/g)). Den Brechpunkt findet ein Weg vom Kamm zurück nach draußen (neun Schritte).
    - **Brechertyp** nach Iribarren ξ = Neigung/√(hb/L0), L0 = 1,56·Tp²: unter 0,2 schäumt nur die Front hinab, ab 0,55 Röhre.
    - `ragged`: noise3 entlang des Kamms verschiebt die Phase. Gleichmäßige Lippen wirken künstlich.
    - Die Tiefe gilt gemittelt mit ±3 Blöcken neben dem Kamm. ±6 gab am Strand ein Horn und gescherte Streifen.
    - `WaterMap.sinkMounds`: kleine Hügel im tiefen Wasser zählen nicht als Untiefe. Vorher stand eine wenige Blöcke lange Lippe mitten in der Bucht.
    - Felsen: Land nimmt den Zustand des nächsten Wassers an. Im Windschatten (`lee`) ist die Welle klein, mit weichen Enden. Wo zwei umgelaufene Wellen aufeinandertreffen (`torn`), ist sie null.
  - **Weißwasser**: `breakerLumps` beult die Fläche aus (gefalteter Rausch: Vorhang, solange die Lippe fällt, danach runde Köpfe). Das Rauschen kommt aus einem 3D-Volumen (`lumpGen`, 128³ R16Float, 16 Zellen, kachelbar, Textur 22) statt aus acht Hashes: `seaTrace` 6,4 → 3,5 ms. `seaGapAt` rechnet die Beulen nur, wenn der Strahl näher ist als ihre größte Höhe.
  - `breakerFoam` und `foamLook` lesen die Schaumtextur auf der **abgewickelten** Welle (`foamXz`): vor dem Kamm führt bergab zum Ufer, dahinter hinaus aufs Meer. Mit `xz + Laufrichtung · Höhe` hob sich beides an einer 45°-Wand auf, und Schaum verschmierte zu Marmor. Die Kräuselwellen (`waterXz`) behalten genau diese alte Formel: Die Abwicklung staucht sie neben Felsen, das gab Punktmuster.
  - Licht durch die Welle zählt nur, was weiter von der Sonne wegzeigt als ebenes Wasser. Sonst wird das ganze Meer zwischen den Wellen blass. Aus demselben Grund gilt die Wassertiefe der Spalte nur dort, wo die Welle wirklich steht.
  - **Auflaufen** (`swashAt`, in `lightScene` vor der Regen-Debugansicht):
    - Nach jedem gebrochenen Kamm läuft ein Film den Sand hoch: Bore = min(0,35·hb + 0,1, 1,4), Höhe 0,9·Bore + 0,12, Weite bis 1,5 + 6·Bore Blöcke (max 10), Dauer 2,2 + 0,45·Weite s, sin-Verlauf.
    - Er nutzt `puddleCover` / `rainWet` (Spiegel, Glanz), hat bewegte Riffel, Meeresfarbe und Spitze mit Schaumkante vorn. Danach bleibt nasser Sand, der über 10 s trocknet.
    - Eine volle Blockstufe hält den Film auf. Deshalb ist der Lab-Strand 6 Reihen flach auf Wasserhöhe. Der Schaum auf dem Film kommt seit dem 25.12. aus `foamLook` statt aus einem groben Zellnetz.
  - **Gischt** (`sprayAt`, `sprayVolume`):
    - Sie entsteht nur auf der Seeseite von Wänden: Der Wandwert muss in Laufrichtung steigen. Wandabstand = 5 − Wand/Steigung. Spitze min(Wand + 1 + 1,2 hk, 0,8 + 3,2 hk).
    - Sie wird hochgeworfen (τ 0,22 s) und fällt zurück. Wolkige Klumpen aus `noise3`.
    - Läuft in **Viertelauflösung im `rayPass`**: G = gestreutes Licht, B = Durchlass. `composite` färbt mit Sonne und Himmel. `rayPass` läuft deshalb auch bei `surfHeight > 0`, Swell-Textur an Index 3.
  - Kosten (25.12., HIGH, 2560×1440, vor → nach dem Neubau, je ein bis drei Läufe, ±5 %): Strand von vorn (surf_d) 46 → 50, seitlich im Brecher (surf_b) 37 → 43, Röhre (surf_j) 49 → 52 fps. ULTRA 54 / 42 / 48 (a/b/d), MEDIUM 78 (d), LOW 117 (d). `surfMap` steht mit 0,7–1,8 ms in den Pass-Zeiten, überlappt aber mit anderen Pässen: Zellen außerhalb des Bildes zu überspringen brachte keine fps. Zwischen den Sets 0 (CPU-Gate `Surf.setNear`). Läuft in einem Benchmark zufällig ein natürliches Set, sind die Zahlen niedriger: `active=true` in der `surf=`-Zeile von `info.txt`. **`#surfhand` hält die Brandung dauernd aktiv**, auch mit Werten nach dem Set: ruhige See mit `--set surf=false` messen.
  - Ruhige See gegen den Stand davor (HIGH): Aussicht 92 → 89, von oben 77 → 74, Ufer 64 → 63 fps.
  - `pow` nur auf `max(…, 0)`. `cos` liefert knapp über ±1, und `pow` einer negativen Basis ist NaN (sah aus wie eine flache, blasse Spiegelfläche). `radians()` gibt es in Metal nicht.
  - **Streifen an der Sandkante** (auch ohne Surf): Die schmale Seitenfläche über der Wasserlinie liegt genau auf der Spaltengrenze. Die WaterMap-Abfrage flackerte zwischen Sand und Meer. Seitenflächen fragen jetzt die Spalte `world.xz − n.xz·0,3` ab (`mapWater`).
  - Menü-Tab **Surf**: Sea State; Surf an/aus (`surf`); Breaker Height (`surfHeight`, 1–8 Blöcke, Standard 5); Height Spread (`surfSpread`, 0–0,8, Standard 0,5); Breaks at Height/Depth (`surfBreak`, 0,55–1,1, Standard 0,78); Every (`surfEvery`, 30–1200 s, Standard 240); Waves per Set (1–8, Standard 4, ±1); Period (`surfPeriod`, 6–14 s, Standard 9); Knopf „Send In a Set Now“. Taste **K** („Send In a Surf Set“). Alte Keys `oceanSurf`/`oceanSurfEvery` entfallen, `oceanSurf = 0` wird zu `surf = false`.
  - Lab `surf_a..l` (Alias `surf`): Sandstrand nordöstlich des Plots (x −292..−256, Wasserlinie z 463), Felsen bei x −273..−269, z 444..448. Der Strand liegt als Insel im offenen Meer, die Sets laufen ringförmig an.
    - Pseudo-Befehl `#surfhand <s>` pinnt ein per Hand ausgelöstes Set auf s Sekunden nach der Taste (`M3Settings.surfDebugTrigger`, nie gespeichert). `--set surfDebugTrigger=<s>` pinnt für den ganzen Lauf und hat Vorrang vor den Stationen (für Zeitreihen). `#surf <s>` pinnt weiter das natürliche Set 0. Jede Station startet ohne Pin.
    - Stationen: Lippe 9,5 (a vorn, b seitlich, h Felsen), Rücken von See 8 (c), gelandet 11 (d, e), Felsen 9/10,5 (g, i), Auflaufen 14 (f), zurücklaufend 19 (j), Anlauf vom Strand 6 (k), von oben 5 (l). Für Anlauf-Bilder `--set oceanHeight=0.1 --set wind=3`.
  - Metal-Compile-Fehler stehen im Client-Log als `metal init failed: program_source:…`. Das Lab läuft dann in „Timed out waiting for capture“. Offline kompilieren geht nicht (Metal Toolchain fehlt).
  - Der Lab-Client beendet sich nach dem Lauf nicht selbst: nach `complete.txt` per SIGTERM schließen. Die erste Station eines `--keep-scene`-Laufs sieht oft eine noch halb gebaute WaterMap.
- „All Waves“ (`waves`) skaliert nur noch die kleine Kräuselung. Dünung und Einlauf-Ringe hängen **nicht** davon ab. Grund: Die Nutzer-Config hatte `waves = 0.06`, und das Meer war flach.

### See

„Wind Waves“ (0–3): nur die kurzen Kaskaden, keine lange Dünung. Dazu Einlauf-Ringe wie bei Teichen.

### Teich, Pool, Brunnen: Einlauf-Wellen statt Wind

- Kein Wind, keine Windrichtung. Der Nutzer will das so.
- Wellen entstehen dort, wo Wasser hineinfällt (Wasserfall, Brunnen) oder hineinfließt (Bach). `WaterMap.mapInflow` legt Startpunkte an: den Fuß von fallendem Wasser (8 Nachbarn) und Mündungen von fließendem in stehendes Wasser. Bei Mündungen liegt die Quelle 1,5 Blöcke flussaufwärts, das gibt kleinere Ringe.
- Die Ausbreitung ist Dijkstra-artig mit `PriorityQueue`. Jede Zelle behält ihren Quellpunkt, daher ist die Distanz echt euklidisch und die Ringe bleiben rund. Um Ecken laufen die Ringe außen herum. Reichweite bis 63 Blöcke.
- Shader: `inflowField` interpoliert bilinear und liefert den Gradienten. `inflowSlope` erzeugt zwei Wellenzüge (k = 5,2 und 8,4, Tiefwasser-Dispersion) mit der Hüllkurve `exp(−d/reach)/√(1+0,6d)` und einer Schwebung. Nahe am Einlauf (d < 2,5) gibt es Schaum und aufgewühltes Wasser.
- Settings pro Klasse: **Inflow Waves** (0–0,5 Blöcke) und **Inflow Reach** (1–48 Blöcke).

### Weitere Wassereffekte

- Reflexion: `screenReflection` (SSR, 26 Schritte plus Verfeinerung). Fällt auf `traceReflection` durch das Voxel-Volumen zurück, danach auf die Himmelskarte (`skyAt`), also mit Wolken.
- Fresnel nach Schlick, Beckmann-Glanz, Glitzerpfad gegen die Sonne.
- Brechung und Tiefe über die Opaque-Capture.
- **Seitenflächen von fließendem und fallendem Wasser** (`fallFace` in `lightScene`): klares Wasser, das den Hintergrund wabernd bricht, Tönung über den Weg durch den Block, Himmelsreflexion bei streifendem Winkel. Wunsch des Nutzers: wie normales Wasser, nur Lichtbrechung, kaum „Wasserstrom“. Details (24.09.):
  - Alles an der Fläche hängt an der **auf die Achse gerundeten** Normale. Mit der rekonstruierten Normale flackerten Streifen beim Vorbeilaufen (`dot(world.xz, across)` verstärkt kleinstes Normalenrauschen bei Weltkoordinaten ~500).
  - Brechung als fester Bildschirmversatz (dünne Schicht lenkt um einen Winkel ab), Stärke **Refraction** (`fallWobble`, 0–2). Liegt der verschobene Punkt vor der Fläche, wird unverschoben gesampelt.
  - Hintergrund Himmel: `skyAt` + Sonnenscheibe (vorher Vanilla-Himmel aus der Opaque-Capture, zu grell).
  - **Wasser hinter dem Fall** (Meer): Die Opaque-Capture enthält kein Wasser, man sah den Meeresboden wie durch Luft („Röntgenblick“). Jetzt läuft der Strahl hinter der Fläche durch die WaterMap (bis 80 Blöcke), findet den Eintritt in stehendes Wasser (nur zwischen Oberfläche und `top − depth`, sonst zählt eine Quelle auf einem Vorsprung mit Luft darunter), nimmt dort Wellennormale (`sampleOcean`), Fresnel, Himmelsreflexion, Absorption und Einstreuung des Gewässertyps.
  - Weiße Streifen nur noch per **White Streaks** (`fallStreaks`, Standard 0,1).
  - **Glasplatten-Fehler (26.12., Nutzer: „wtf ist mit den wasserfällen“)**: Stand hinter dem Vorhang Wasser, spiegelte dessen Seitenfläche den vollen Himmel, und Sonne und Himmel wirkten auch im Schatten. Der Fall sah aus wie eine hellblaue Wand. Jetzt: Eintritt von der Seite ohne Himmelsspiegel (`fromSide`), Sonne × `shadow`, Himmel × `skyVis`, und die Reflexion der Fallfläche geht bis 90 Blöcke durch `traceReflection` (Fels statt Himmel).
  - Das weiße Muster hängt an der Fallzeit: Stränge ziehen sich mit der Fallhöhe in die Länge und werden dichter. Stufen im Bach (Fallhöhe unter etwa 5) sind von oben an weiß.
  - `fallSide` (früh in `lightScene`): Seitenpixel eines fallenden Wassers zählen nie als Meeresoberfläche (`rasterSea`, `mapWater`). Sonst wurde das unterste Band auf Meereshöhe zu „Meer dahinter“ (dunkle Kästen am Fuß).
  - Unter einem Fall ist die Spalte in der WaterMap „fallend“. Die Oberfläche dort nimmt die Werte einer nicht fallenden Nachbarspalte (Meer, Becken), sonst stand dort ein dunkles Quadrat.
  - Lab: Stationen `waterfall_a..d` (Alias `wasserfall`), freischwebender Stein mit Quelle über dem Meer nördlich des Plots, vier Kamerapunkte nebeneinander (Vorbeilaufen).
  - **Behind-Pass (24.09. abends)**: Hinter dem Fall war alles „Vanilla“ (Opaque-Capture nur grob mit den Werten des Fallpixels beleuchtet, Huhn mit Vanilla-Schatten, Meeresboden sichtbar). Jetzt laufen `probePass` und `lightScene` ein zweites Mal auf `gOpaqueTex`/`gOpaqueDepthTex` nach `gBehindProbeA/B` und `gBehindTex` (`passKind` = 1 in Puffer 3). Beide verlassen jedes Pixel sofort, außer `behindFallNeeded` findet eine Fall-/Fließwasserseite davor (5 Taps im Radius der Brechung). Der Hauptpass liest `gBehindTex` als Textur 15 (`aux`; im Behind-Pass ist Textur 15 die echte Tiefe). Alpha: 0 übersprungen, 0,5 trocken, 1 Wasser gezeichnet.
  - Im Behind-Pass wird ein Boden unter Wasser (Pool, See, ruhiges Meer) auf die Wasseroberfläche der WaterMap gehoben und bekommt das volle Wassermodell (Schaum, Brechung). Der alte WaterMap-March im Hauptpass läuft nur noch bei Alpha 0,5. Das FFT-Meer macht im Behind-Pass `marchSea` selbst.
  - Brechung vertikal nur 35 % der horizontalen (sonst Zickzack-Bänder am Horizont).
  - **Aufprall** (`fallImpact`, Regler Water → Waterfalls → Impact, 0–2, Standard 1): Fallhöhe = `top` der höchsten fallenden Spalte um den Eintrittspunkt minus Pooloberfläche; Wirkung `smoothstep(3, 14, Höhe)`. Größerer Brodelkreis, Weißwasser nach außen, höhere Ringe; am Fall selbst die untersten 0,6–2 Blöcke weiß aufgebrochen. Poolhöhe am Fall: nur Nachbarspalten **unterhalb** des Punkts (sonst zählt die Quelle oben auf dem Vorsprung).
  - Spalte mit Quelle auf einem Vorsprung (Luft darunter, `y < Boden der Spalte`): Oberfläche darunter nimmt den Nachbarpool (wie bei fallenden Spalten).
  - Debug-Wasseransichten (`debugMode` > 21,5): Fallseite = R Fallhöhe/16, G Pool gefunden, B Höhe über Pool/4 (vorher einfarbig orange).
  - Lab: `tallfall_a..c` (Alias `fall`): 15 Blöcke tiefer Fall in ein Becken westlich der Hütte (x −351, z 490), Huhn dahinter bei z 483. GPU dort 12–16 ms.
- Unterwasser: Der Vanilla-Wassernebel wird nach hinten geschoben. Metal macht Absorption, Einstreuung, Caustics und Lichtstrahlen (`underwaterRays`). Stand 24.09. abends (Nutzer: „wie in echt“):
  - **Seetang, Seegras, Korallen** sind im Voxelgitter Pflanzen (Material 64 + Plant-ID, Opazität 72), nicht Wasser (`VoxelGrid.isWaterPlant`). Vorher Material 255: als Wasser geshadet, „keine Textur“.
  - **Fische/Mobs im Wasser**: `isWater` gilt nur, wenn vor der Opaque-Capture etwas Durchsichtiges liegt (`frontLayer`). Sonst traf der Material-Voxel hinter dem Fisch Wasser.
  - **Oberfläche von unten** (`fromBelow`): erkannt über Höhe (WaterMap-`top` oder Kamera + `camDepth`) plus `frontLayer`; der Material-Voxel liegt dort in der Luft darüber. Snell-Fenster (Brechung ins Freie, Himmel, Dinge über Wasser aus der Opaque-Capture, ×1,78 = n²), außerhalb Totalreflexion mit Screen-Space-Spiegelung über die Opaque-Tiefe (Pool zeigt gespiegelte Fliesen), Fallback `underwaterRadiance`. Wellen je Klasse gedämpft (Pool/Teich 0,2, See 0,55, Meer 1).
  - `underwaterMedium` + `underwaterRadiance` (Shaders.metal): Sicht nach oben hell, nach unten dunkel, Sonnenhalo an gebrochener Position, alles dunkelt mit `camDepth` (rot zuerst). Extinktion aus `waterOptics` ×0,55/×0,3 (Sicht ~20–30 Blöcke).
  - Himmelslicht unter Wasser: `underwaterSkyVis` nimmt das Sky-Light an der Oberfläche über dem Punkt (Minecraft zieht 1 pro Wasserblock ab, Boden auf 15+ Blöcken war schwarz); Überhänge erkennt es am Sky-Light unter dem Erwarteten. Auch für die Strahlen im Ray-Pass.
  - `traceSun`: reines Wasser (Opazität 45, Material 255) wirft keinen Schatten mehr; das Licht nimmt dafür im Unterwasserblock mit der Tiefe ab (`exp(-(σa·0,7)·Tiefe)`). A/B am See: kein sichtbarer Unterschied über Wasser.
  - Caustics entlang des gebrochenen Sonnenstrahls projiziert, mit Tiefe weicher.
  - Schwebeteilchen jetzt in voller Auflösung in `lightScene` (6 Proben entlang des Strahls). Die alten Viertelauflösungs-Klumpen im Ray-Pass und Vanillas `UNDERWATER`-Partikel (dunkle Quadrate, `ParticleEngineMixin`) sind aus.
  - Lab: `reef_a..d` (Alias `reef`): Tangwald auf Sand 19 Blöcke tief bei x −326..−306, z 436..460, Kabeljau, Lachs, Tropenfische, Tintenfisch (NoAI, NoGravity). Die grünen Flächen links oben sind die Sandkante der ausgehobenen Grube, kein Fehler.
  - Das Lab läuft standardmäßig in `lab-instance/`, nie in `play-instance/`. Der Launcher nimmt die Asset-Cache-View aus `play-instance/minecraft-cache-view/` (nur lesen).
- Regentropfen-Ringe (`rainRipples`) bei Regen.

### Wasser-Settings im Menü (Tab Water)

Global: Quality, Reflections, All Waves, Tint, Farbe, Underwater, Underwater Rays, Distanz, Wind, Wind From, Foam.
Unter „Water Bodies“ pro Klasse: Farbe (Auto, 8 Typen oder eigene RGB-Farbe), Klarheit. Außerdem:

- Ozean: Wave Height, Breaking
- See: Wind Waves
- Alle Klassen: Inflow Waves, Inflow Reach

JSON-Schlüssel: `<klasse>Waves`, `<klasse>Inflow`, `<klasse>Reach`, `<klasse>Colour`, `<klasse>R/G/B`, `<klasse>Clarity` mit `<klasse>` = fountain, pond, lake, ocean oder pool. Neue Settings brauchen: ein Feld in `M3Settings`, `toJson`/`applyJson`, Reset und Profile, einen Regler im Menü, `params[]` und das Uniform.

## Bauen, installieren, Instanz starten und beenden

Die Befehle in diesem Abschnitt sind so erprobt. Alle laufen über das Bash-Tool, jeweils mit `timeout: 600000` (10 Minuten), weil Build und Lab lange dauern.

### Voraussetzungen (vorhanden, nur prüfen, wenn etwas fehlt)

- Python-Umgebung `.venv/` im Projekt (Python 3.14) mit `minecraft_launcher_lib`. Immer `./.venv/bin/python` nehmen, nie das System-Python.
- Java: `/Library/Java/JavaVirtualMachines/temurin-21.jdk`. Das Startskript nimmt es automatisch. Ein JDK 25 ist auch installiert, wird aber nicht genutzt.
- Minecraft-Verzeichnis `~/Library/Application Support/minecraft` mit der Version `fabric-loader-0.16.14-1.21.4`. Dort fehlt der Asset-Index `19.json`. Das Skript nimmt deshalb automatisch `play-instance/minecraft-cache-view/` (enthält `19.json`).
- Instanzen: `lab-instance/` (Welten `capture_ground` und `tour`) für Lab und Benchmark, `play-instance/` gehört dem Nutzer. Mods in beiden: `fabric-api.jar`, `sodium.jar`, `iris.jar` (Shader aus), `m3render.jar`.
- Offline-Konto: Name `m3render` (UUID fest in `launch_client.py`, damit die Spielerdaten in den Welten passen), Token `0`. Kein Launcher, kein Login.

### Versteckter Client

`--hidden` (in `launch_client.py` und `run_shader_lab.py`) startet den Client ohne Fenster, ohne Dock-Symbol und ohne Fokus. Bilder und Messwerte sind gleich, das Spiel rendert in sein eigenes Ziel. Immer benutzen, damit kein Fenster auf dem Bildschirm des Nutzers aufgeht. Für dieselbe Größe wie ein Retina-Fenster mit 1280×720: `--hidden --width 2560 --height 1440`.

### Schritt 1: Bauen

```sh
cd "/Volumes/T7 Shield/notsoimportant/m3render"
find . -name "._*" -delete 2>/dev/null
rm -rf build/tmp/compileJava/compileTransaction
./gradlew build -q 2>&1 | grep -iv "hinweis\|deprecat" | tail -20
```

- `._*` sind AppleDouble-Dateien der exFAT-Platte. Sie stören den Build, deshalb vorher löschen.
- `compileTransaction` löschen verhindert den Gradle-Fehler zum Stash-Verzeichnis auf exFAT.
- Deutsche Meldungen mit „Hinweis“ sind Warnungen von javac, keine Fehler.
- Gradle baut auch `native/` über `build.sh` (clang++, arm64) zu `libm3metal.dylib`. `Shaders.metal` kommt als Quelltext ins Jar (`natives/darwin-aarch64/Shaders.metal`) und wird erst im Spiel kompiliert. Ein Shader-Fehler zeigt sich also **nicht** beim Build, sondern erst in `info.txt` unter `metalError`.
- Prüfen, ob eine Änderung im Jar ist: `unzip -p build/libs/m3render-1.0.0.jar natives/darwin-aarch64/Shaders.metal | grep -c "<neuer Text>"`.

### Schritt 2: Eigenen alten Client beenden

Ein laufender Client behält das alte Jar. Das Lab-Skript bricht außerdem mit Exit-Code 3 ab, wenn schon ein Client für `lab-instance` läuft. Deshalb zuerst prüfen:

```sh
cd "/Volumes/T7 Shield/notsoimportant/m3render"
P=$(ps -axo pid=,command= | grep "[n]et.fabricmc" | grep -- "--gameDir $(pwd)/lab-instance" | awk '{print $1}')
echo "pid=$P"; [ -n "$P" ] && ps -o lstart= -p $P
```

- Nur beenden, wenn der Client von dir in dieser Sitzung gestartet wurde (Startzeit `lstart` passt zu deinem Lauf). Einen Client des Nutzers nicht anfassen, sondern nachfragen.
- Beenden, immer SIGTERM, nie `kill -9`:

```sh
kill -TERM $P
for i in $(seq 1 60); do ps -p $P >/dev/null || { echo closed; break; }; sleep 1; done
```

- Minecraft speichert die Welt beim Beenden und gibt `session.lock` selbst frei. `session.lock` nie löschen.

### Schritt 3: Jar installieren

```sh
cd "/Volumes/T7 Shield/notsoimportant/m3render"
cp build/libs/m3render-1.0.0.jar lab-instance/mods/.m3render.jar.new
mv -f lab-instance/mods/.m3render.jar.new lab-instance/mods/m3render.jar
```

Kopieren und dann umbenennen, damit nie ein halb geschriebenes Jar im Mods-Ordner liegt. In `play-instance/mods/` nur auf Wunsch des Nutzers, gleiches Muster.

### Schritt 4a: Starten über das Shader Lab (Normalfall)

```sh
cd "/Volumes/T7 Shield/notsoimportant/m3render"
./.venv/bin/python scripts/run_shader_lab.py --hidden --width 2560 --height 1440 --stages ocean,teich 2>&1 | tail -15
```

Ablauf im Skript:

1. Es schreibt `lab-instance/m3render-debug/shader-lab.request` (Run-ID, `images=`, `rebuild=`, optional `stages=` und `settings=`).
2. Es ruft `scripts/launch_client.py` auf. Das startet den Fabric-Client direkt mit Quick Play in die Welt `capture_ground` (`--world tour` für die Benchmark-Welt), Fenster 1280×720 oder mit `--hidden` gar keins.
3. Der Mod liest den Request, sobald die Welt geladen ist, baut die Szene, fährt die Stationen ab und schreibt die Bilder.
4. Das Skript wartet auf `complete.txt` (Standard 900 s, mit `--timeout` änderbar) und gibt die Zusammenfassung aus. Exit 0 heißt fertig.

Danach **läuft der Client weiter**. Vor dem nächsten Build oder Lauf wieder Schritt 2.

Zweiter Lauf im selben, noch offenen Client (kein Neustart, kein neues Jar):

```sh
./.venv/bin/python scripts/run_shader_lab.py --attach --keep-scene --stages ocean --images final
```

Den Lab im Hintergrund laufen lassen, wenn man parallel arbeiten will:

```sh
./.venv/bin/python scripts/run_shader_lab.py > <scratchpad>/lab.log 2>&1
```

(Bash-Tool mit `run_in_background: true`.)

### Schritt 4b: Nur den Client starten (ohne Lab)

```sh
cd "/Volumes/T7 Shield/notsoimportant/m3render"
./.venv/bin/python scripts/launch_client.py --instance "$(pwd)/lab-instance" --hidden --width 2560 --height 1440
```

- Das Skript kehrt sofort zurück und gibt `Started direct Fabric client (PID <pid>)` aus. Diese PID merken, sie wird zum Beenden gebraucht.
- Optionen: `--world` (Standard `capture_ground`), `--width`/`--height` (Standard 1280×720), `--instance` (Standard `play-instance`, für Tests `--instance "$(pwd)/lab-instance"` angeben). **Immer absoluter Pfad**: das Skript startet mit `cwd` = Instanz, ein relativer Pfad landet in `lab-instance/lab-instance` (ohne Mods, leere „New World“).
- JVM: `-Xmx6G -Xms2G -XstartOnFirstThread -XX:+UseZGC` (Grund siehe „Architektur und Tempo“), `JAVA_TOOL_OPTIONS=-Dorg.lwjgl.glfw.macos.hidpi=false`.
- Danach Aufträge über Dateien in `lab-instance/m3render-debug/`: `request` (F8-Dump), `shader-lab.request` (über `--attach`), `ui.request` (Menü-Screenshots).
- Auf ein Ereignis warten, indem man das Log abfragt. Beispiel für die Menü-Screenshots:

```sh
echo 1 > lab-instance/m3render-debug/ui.request
cd lab-instance
for i in $(seq 1 200); do
  grep -q "shader menu screenshots written" logs/latest.log 2>/dev/null && { echo done; break; }
  grep -q "Crash report\|Exception in thread" logs/latest.log 2>/dev/null && { echo crash; break; }
  kill -0 <pid> 2>/dev/null || { echo "client exited"; break; }
  sleep 1
done
```

### Logs und Erkennungszeilen

- `lab-instance/m3render-live-test.log`: stdout des Clients, wird fortlaufend angehängt.
- `lab-instance/logs/latest.log`: normales Minecraft-Log des aktuellen Starts.
- Wichtige Zeilen: `metal backend ready` (Shader kompiliert), `M3 Render ready  O shader menu  G toggle  F8 debug dump`, `starting shader lab run …`, `shader lab stage i/n: <station>`, `shader lab capture finished: <station>`, `shader lab run <id> complete at …`, `shader menu screenshots written`.

### Wenn der Start hängt

- Der Client bleibt im Titelbildschirm (Quick Play hat nicht gegriffen, z. B. `UnknownHostException` oder fehlender Asset-Index im Log): Der Nutzer öffnet `capture_ground` von Hand. Danach mit `--attach` weitermachen. Der wartende Request wird beim Weltbeitritt verarbeitet.
- `That position is not loaded` im Log: Die Szene wurde gebaut, bevor die Chunks da waren. Das Lab teleportiert deshalb zuerst und wartet 60 Ticks. Wenn es trotzdem auftritt, die Wartezeit in `DebugScene.buildSetupCommands` erhöhen.
- Timeout ohne `complete.txt`: Die Teilbilder liegen trotzdem im Run-Ordner. Das Ende von `logs/latest.log` lesen und nach Exceptions suchen.

## Debuggen

### Shader Lab (Hauptwerkzeug)

Kurz:

```sh
cd "/Volumes/T7 Shield/notsoimportant/m3render"
./.venv/bin/python scripts/run_shader_lab.py --list
./.venv/bin/python scripts/run_shader_lab.py --stages ocean,pool
./.venv/bin/python scripts/run_shader_lab.py --stages wasser --set oceanHeight=2 --set breaking=1.5
./.venv/bin/python scripts/run_shader_lab.py --attach --keep-scene --stages ocean --images final
```

- Stationen: blocks, flowers, rose_closeup, long_shadow, water_surface (Quarz-Pool mit Wasserspeier), water_fountain, water_steps, water_lake, water_ocean, ocean_glitter, underwater, reef_a..d, surf_a..l, mobs, night, rain. Aliase: reef, surf, ocean/ozean/meer, pond/teich/pool, fountain/brunnen, steps/stream/bach, lake/see, water/wasser, plants, shadow.
- `--images auto` (Standard) schreibt nur die passenden Diagnosebilder. `final` schreibt nur das Endbild, `all` alle Bilder.
- `--set KEY=VALUE` gilt nur für diesen Lauf. Die Nutzer-Config wird danach wiederhergestellt.
- **Messen immer mit `--set preset=HIGH`** (oder einem anderen Preset). Die eigene Config der Lab-Instanz (`lab-instance/config/m3render.json`) hat Render Scale 0,65; ohne Preset sind die Zahlen nicht vergleichbar.
- In Szenendateien (`--scenes`): `#set preset="HIGH",surf=false` ändert Einstellungen ab dieser Station bis zum Ende des Laufs, `#fly <Blöcke/s>` bewegt den Spieler gleichmäßig in Blickrichtung (Ruckler beim Laden messen), `#turn <Grad/s>` dreht den Kopf bis zur Aufnahme (Schlieren und Muster in Bewegung finden).
- Der Lab-Request wird erst vollständig geschrieben und dann umbenannt. Vorher las der Mod manchmal eine halbe Datei und baute die Lab-Fläche in der falschen Welt.
- Die Szene liegt bei x=−300, z=500 in der Welt `capture_ground`. Der Setup-Schritt teleportiert zuerst dorthin und wartet 60 Ticks (`#wait 60`). Sonst sind die Chunks nicht geladen.
- Ausgabe: `lab-instance/m3render-debug/shader-lab/<run-id>/<station>_20_final.png` plus `info.txt`. `complete.txt` bedeutet fertig.
- Das Skript startet selbst einen Client, wenn keiner läuft. Läuft schon einer, bricht es ab. Dann `--attach` nehmen.
- Danach den eigenen Client beenden. Die PID des Clients hat `--gameDir .../lab-instance` und `net.fabricmc` in der Kommandozeile:
  ```sh
  ps -axo pid=,command= | grep "net.fabricmc" | grep "lab-instance"
  kill -TERM <pid>
  ```
- Bilder mit dem Read-Tool ansehen. So wurde bisher jede Änderung visuell geprüft.
- Kleine Fehler (Kanten, Säume) per PIL-Ausschnitt mit Nearest-Vergrößerung ansehen (`.venv/bin/python`, `Image.crop(...).resize(..., Image.NEAREST)`), Endbild neben `05_raw`, `03_normals` und `28_puddles`.
- Kanten-Stationen `edges_a..c` (Alias `kanten`): Cobble-Mauerecke, Ziegel-/Steinziegelwand, Material-Reihe. Bildsatz `all`.

### Kanten (24.09. behoben)

- **Punktierte helle Linie** an Innenkanten (Block auf Boden): `reconstructNormal` nahm die Seite mit dem kleineren Tiefenschritt, in Innenecken die falsche Fläche. Jetzt je Seite zwei Samples und lineare Extrapolation der Fenstertiefe; die Seite, deren Ebene durch den Pixel läuft, gewinnt.
- **Dunkle Keile mit hellen Rändern** an Relief-Ecken (Cobble, Ziegel, Holz): `carvedSurface` riet die Flächenachse aus der geneigten Normale. Buckel an der Kante kippen über 45°, dann wurde der falsche Vanilla-Flächenton herausgerechnet. Jetzt: die offene Fläche (Nachbarvoxel nicht solide), unter deren Ebene der Punkt am wenigsten tief liegt.

### F8-Dump und Diagnosebilder

F8 im Spiel oder eine leere Datei `<instanz>/m3render-debug/request` schreibt alle Bilder nach `<instanz>/m3render-debug/`. Wichtige Bilder:

| Bild | Inhalt |
| --- | --- |
| `20_final.png` | Endbild |
| `00_before` / `01_after` | Albedo-Eingang / eigene Beleuchtung |
| `06_shadows` | Schattenterm |
| `19_entshadow`, `21_shadowmap`, `22_shadowuv`, `23_sunvis` | Entity-Schatten, Tiefenkarte, Karten-UV, Sonnensichtbarkeit |
| `09_voxels`, `11_voxhit`, `12_voxlight`, `18_voxsolid` | Abdeckung, Treffer und Licht im Voxel-Volumen |
| `24_waterclass` | Klassen: Brunnen pink, Teich grün, See cyan, Ozean blau, Pool gelb. Gedimmt heißt nur Voxel-Schätzung. Weiße Bänder im 2-Block-Abstand zeigen die Einlauf-Distanz. Orange: Seiten von fallendem Wasser. |
| `25_waterdepth` | R = Tiefe/8, G = Tiefe/32, B = Opaque-Capture aktiv |
| `26_waterwaves` | Neigung und Schaum |
| `29_watermap` | Draufsicht der WaterMap, Norden oben, 1 Pixel pro Spalte: Land dunkel, Brunnen weiß, Teich grün, See cyan, Pool magenta, echtes Meer blau, angeschlossenes Meer violett, Surf-Spalten orange gepunktet, Kamera rotes Kreuz. Daneben `29_watermap.txt`: Meereskörper mit Fläche, Ozean-Biom-Spalten, offenem Rand (`rim`), Schwelle (`seaRim`). Gruppe `water`. |

`info.txt` enthält Kamera, Sonne, GPU-Zeit (Durchschnitt/Peak), `metalError`, Voxel-Status (`missingChunks`), Shadow-Map-Werte (`minDepth`, `casters`) und Wasserwerte (`water=` Klassenzählung, `inflow=`, `oceanHeight`, `swellScale`, `seaSurface`).

Neue Debug-Ansicht: in `PostPipeline` einen `runDebug(..., mode, "NN_name.png")` eintragen. Im Shader den Zweig für `u.debugMode` ergänzen: Modi 1–21 früh in `lightScene`, Wasser-Modi über 21,5 im Wasserzweig. In `DebugDump.wants` die Bildgruppe für `--images` pflegen.

### Weitere Hilfen

- Menü-Screenshots: `lab-instance/m3render-debug/ui.request` anlegen. Ergebnis: `lab-instance/screenshots/m3ui_<tab>.png`.
- Tasten im Spiel: **O** Menü, **G** Pipeline an/aus, **F8** Dump.

## Performance-Referenz

Messaufbau: 2560×1440, M3 Pro, `maxFps:260` und `inactivityFpsLimit:"minimized"` in der Lab-`options.txt` (sonst deckelt die AFK-Grenze auf 30 FPS und die Messung ist wertlos). Kein zweiter Client darf laufen, sonst teilen sie sich die GPU.

Mittel über die 17 Szenen der Tour, 25.12., versteckter Client, Meer hinter dem Weltrand und alle neuen Effekte an:

| Lauf | fps im Mittel | langsamste Szene | P99 je Szene | fps am 25.09. |
| --- | ---: | ---: | --- | ---: |
| Vanilla (Sodium) | 504 | 436 | 4–6 ms | 424 |
| Complementary r5.8.1 | 55 | 49 | 26–34 ms | 55 |
| LOW | 154 | 131 | 8–10 ms | 83 |
| MEDIUM | 103 | 88 | 11–14 ms | 56 |
| HIGH | 77 | 63 | 13–19 ms | 42 |
| ULTRA | 72 | 59 | 14–20 ms | 37 |

Einzelwerte stehen in `docs/benchmark.md`. In `info.txt` steht unter `profile=` das Preset, mit dem eine Station wirklich lief. Diese Zeile vor jedem Vergleich prüfen: Bis zum 25.12. nahm der Mod bei klein geschriebenem Namen (`preset=high`) still neutrale Werte und meldete `MEDIUM`. Jetzt ist die Schreibweise egal, und `run_shader_lab.py` bricht bei unbekannten Namen ab.

Weitere Messungen vom 25.12.:

- Varianten aus/an (HIGH, Dorfstraße): 45 / 78 fps. HIGH mit Ray Tracing 67 statt 82.
- Flug mit 25 Blöcken/s: 118–120 fps, P99 11 ms.
- Brandung: siehe Surf-Sets, „Kosten“.
- Meer hinter dem Weltrand: 3–8 % auf HIGH, wenn das Meer im Bild ist.
- **Übergabe GL↔Metal** (nur 1.21.4): `glFlush` statt `glFinish`. Die GPU führt die Arbeit in der Reihenfolge der Übergabe aus (GL-Kopien, dann Metal, dann GL-Blit), während die CPU den Rest des Frames baut. `gpuAvgMs` kommt aus einem Completion-Handler; GL- und Metal-Arbeit überlappen sich, zählt also nur grob. Entscheidend sind fps und P99. `--set strictSync=true` (nur Lab) schaltet die alte serielle Übergabe zum Vergleich ein.
- **Render Scale** (`renderScale`, 0,5–1, Tab Looks > Performance): `lightScene` läuft auf einem kleineren Gitter (`gLitTex`), die Probes auf der Hälfte davon. `composite` skaliert mit `upsampleLit` hoch: 4 Gitterzellen, nach Tiefe gewichtet, und die Texturdetails kommen als Verhältnis Pixelfarbe / Zellfarbe zurück. Das geschieht in dem Anteil, den `lightScene` in Alpha schreibt (`detail`: 1 für Textur × Licht, 0 für Himmel, Wasser, Spiegelungen, Nebel). Damit das stimmt, liest `lightScene` `raw` **nearest** (gleiches Pixel wie die Tiefe). 0,35 bringt gegenüber 0,5 kaum etwas mehr (Fixkosten), daher Minimum 0,5.
- **Messen**: `--set preset=LOW` wendet im Lab zuerst ein eingebautes Preset an, die anderen `--set` kommen darüber. `--set perfSkip=<Bits>` lässt Teile weg (nur Zeitmessung, das Bild ist dann falsch): 1 Ozean-FFT, 2 Himmel, 4 Probes, 8 Behind-Pass, 16 `lightScene`, 32 Bloom, 64 rayPass, 128 composite, 256 Pfützen-Update; in `lightScene`: 512 alles (früh raus), 1024 Meer-Marsch (`marchSea`, `seaBeam`, `seaTrace`), 2048 alles ab der Schattierung, 4096 volles Wassermodell, 8192 Nässe, 16384 Relief. **32768** misst jeden Pass einzeln per GPU-Zeitstempel (`passes:` in der `timings=`-Zeile von `info.txt`); die Pässe überlappen sich, die Zeiten also nicht addieren. **65536** erzwingt die allgemeinen Kernel ohne Varianten. **131072** lässt die Lichtboxen der Wolken aus, **262144** `cloudView`. Die Bits 512–16384 tun das auch, deshalb nur untereinander vergleichen.
- **`noinline` für seltene, große Funktionen**: `openSea` deckt nur ein paar Pixelzeilen, belegte eingebettet aber in ganz `lightScene` Register. Mit `__attribute__((noinline))` fiel `light` am Ufer von 8,5 auf 7,2 ms. Bei `breakerLook`, `marchSea`, `seaGapAt`, `screenReflection`, `waterColumnAt` und den Unterwasser- und Explosionsfunktionen brachte es nichts oder schadete. Einzeln messen, und zwar abwechselnd (A B A B): Dieselbe Jar schwankt je nach Last des Macs um 10 %.
- `info.txt` jeder Station: `fpsAvg`, `frameP50Ms`, `frameP99Ms`, `fpsLow1` über die letzten 2 s. Die erste Station eines frischen Clients läuft oft noch mit den allgemeinen Kernels.
- `composite` liest das Bloom-Ziel nur, wenn der Bloom-Pass lief. Vorher gab es bei `bloom 0` (LOW) nach frischem Start oft ein komplett schwarzes Bild: Uninitialisierter GPU-Speicher enthielt NaN, und NaN × 0 bleibt NaN.
- **Vergleich mit Complementary** (`docs/benchmark.md` und Vergleichsbilder `docs/images/compare_*.jpg` vom **26.12.**, `Natural` Look, DoF auf HIGH/ULTRA an, `fps_chart_2026-12.png`; Tour und Skripte in `scripts/benchmark/`): 17 Szenen in normaler Welt (`lab-instance/saves/tour`, Seed `hyperreal-2026`), Augenhöhe, FOV 70 (`fov:0.0` in der Lab-`options.txt`). `run_benchmark.sh` setzt temporär `overrideWidth:2560`/`overrideHeight:1440` und startet `--hidden` mit `--set gradeLook=Natural` (Cleanup-Trap stellt `iris.properties` und `options.txt` wieder her). Am 26.12. lief `CacheDelete`/`deleted` mit 1,6–3,9 CPU-Kernen im Hintergrund (Vanilla 315 statt 504, LOW 117 statt 154, MEDIUM 91, HIGH 62, ULTRA 60, Complementary 53 fps). Tour-Stationen kommen mit `--scenes <datei>` (`name|befehl;befehl`). `#wait N` wirkt auch als letzter Befehl einer Szene. `--set preset=OFF` schaltet den Metal-Pass aus; die Station schreibt dann `renderer=vanilla|iris`. Für Complementary bei geschlossenem Lab-Client in der Lab-`config/iris.properties` `enableShaders=true` und `shaderPack=ComplementaryReimagined_r5.8.1.zip` setzen, danach zurück.
- LOW schaltet Tiefenschärfe, Bloom, Sonnenstrahlen, Glare, Kantenglättung und Mob-Mesh-Schatten ab und nimmt die kleinsten Strahlzahlen. Wolken bleiben: Sie kosten auch mit dem neuen Modell nur etwa eine halbe Millisekunde. Wasserdistanz 12; jenseits davon übernimmt eine einfache Meerfarbe, die an das volle Modell anschließt.

## Bekannte offene Punkte

- Keine zeitliche Akkumulation für AO und Schatten (leichtes Rauschen in Bewegung).
- Punktierte Linie an manchen Blockkanten der Quarz-Villa (klein).
- `waterDistance=6` zeigt einen kleinen bläulichen Fleck im Wasser.
- Brandung: kleines dunkles Loch in der Lippe dicht am Strand (`surf_d`, `surf_i`); der Schatten des Spielers auf Wellen hat stufige Ränder; direkt am Kamm zieht der Schaum auf der Rückseite noch Schlieren (`surf_e`).
- `rayPass` und `composite` haben noch keine Varianten.
- Beine von Kühen im Entity-Schatten sind nicht klar bestätigt.
- Brunnen-Erkennung nutzt noch `SPLASH_REACH = 3` für „fed“-Becken.
