# Mesocco – San Bernardino for Assetto Corsa

[Italiano](README.md) · **English** · [Dialett de Mesòcch](README.mesocco.md)

![The start on the station square in Mesocco](immagini/01_stazione_mesocco.jpg)

The cantonal road from Mesocco to San Bernardino (Graubünden, Switzerland) via Pian San Giacomo,
climbing from 766 to 1632 m above sea level: from the station square in Mesocco to the petrol station
at the far end of San Bernardino.

## Pictures

| | |
|---|---|
| ![The cobbled street in Mesocco](immagini/02_mesocco_ciottolato.jpg) The cobbled street in Mesocco | ![Climbing above Mesocco](immagini/03_salita.jpg) Climbing above Mesocco |
| ![The stone wall before Pian San Giacomo](immagini/04_muro.jpg) The stone wall before Pian San Giacomo | ![A bend in the woods](immagini/05_curva.jpg) A bend in the woods |
| ![The village of San Bernardino](immagini/06_san_bernardino.jpg) The village of San Bernardino | ![The stream in San Bernardino](immagini/07_torrente.jpg) The stream in San Bernardino |
| ![The round church](immagini/08_chiesa.jpg) The round church | ![The petrol station where the climb ends](immagini/09_distributore.jpg) The petrol station where the climb ends |
| ![The start with its traffic lights](immagini/10_partenza.jpg) The start with its traffic lights | ![The downhill finish in Mesocco](immagini/11_arrivo.jpg) The downhill finish in Mesocco |

The pictures are rendered from the 3D model of the track. They are not screenshots of the game.

## Download

**[Download the latest version](https://github.com/MarcoPicoW/SanBe-/releases/latest/download/mesocco_san_bernardino.zip)** · [All versions](https://github.com/MarcoPicoW/SanBe-/releases)

On the Releases page, download `mesocco_san_bernardino.zip`. The "Source code" files that GitHub adds
and the "Code > Download ZIP" button do not contain the playable track.

## Installation

1. Delete the old folder `assettocorsa/content/tracks/mesocco_san_bernardino`, if there is one.
2. Drag the zip into Content Manager, or copy the folder `mesocco_san_bernardino`
   to `assettocorsa/content/tracks/`.
3. Choose a route and start a Practice, Hotlap or Race session (answer Yes to the "circuit" warning).

More details (vegetation, racing line arrows, borders) in [LEGGIMI.txt](pista/LEGGIMI.txt), in Italian.

## Routes

| Route | Direction | Length | Folder |
|---|---|---|---|
| Mesocco – San Bernardino | uphill | 14.8 km | main |
| Mesocco – Pian San Giacomo | uphill | 5.5 km | `mesocco_pian` |
| Pian San Giacomo – San Bernardino | uphill | 9.2 km | `pian_sanbernardino` |
| San Bernardino – Mesocco | downhill | 14.8 km | `discesa` |
| San Bernardino – Pian San Giacomo | downhill | 9.2 km | `discesa_sanbernardino_pian` |
| Pian San Giacomo – Mesocco | downhill | 5.5 km | `discesa_pian_mesocco` |

Every route has three sectors. With Custom Shaders Patch the times appear on the screen, with the difference from your best.

## What is in the repo

```
pista/                          exactly what goes into the zip
  LEGGIMI.txt                   instructions for players (Italian)
  mesocco_san_bernardino/       track folder (the layout Assetto Corsa expects)
    *.kn5                       3D models: collisions, terrain, road, walls, houses, villages,
                                trees, grass, routes
    models*.ini                 models loaded by each route
    ai/ data/ map.png           main route
    <route>/                    ai, data and map of the other routes
    ui/                         names, descriptions and previews
    extension/                  Custom Shaders Patch settings
dati/case_schede.csv            one line per building: type, floors, colours, source
immagini/                       pictures of this page
strumenti/crea_zip.py           checks the track and builds the zip
strumenti/generatore.zip        scripts that generate the track
strumenti/pulizia.zip           scripts that clean up the graphics of the finished track
HANDOVER.md                     how to build other tracks (in Italian)
.github/workflows/release.yml   publishes the zip for every new version
```

The `.kn5` and `.ai` files are stored with [Git LFS](https://git-lfs.com): install it before cloning.

## Publishing a version

1. Change the files in `pista/`, update `CHANGELOG.md`, commit and push.
2. Create the tag and push it:

   ```
   git tag v1.3.0
   git push origin v1.3.0
   ```

GitHub checks the track, builds the zip and attaches it to the new Release.
To build the zip on your own computer: `python strumenti/crea_zip.py` (the result is in `dist/`).

## Data sources

- © swisstopo: swissTLM3D, swissALTI3D, SWISSIMAGE, swissBUILDINGS3D
- Official cadastral survey, Canton of Graubünden, via geodienste.ch
- LiDAR vegetation height and forest mixture: NFI/LFI (FOEN, WSL)
- Federal Register of Buildings and Dwellings (FSO)
- Figure at the start: MakeHuman base mesh (CC0), dressed and posed for this track

## Photographs used as reference

The textures of the façades, the churches and the station (`paesi.kn5`) are drawn: only measurements, colours and
layout come from the freely licensed photographs listed here. The textures are released under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).

| Author | Photographs | Licence |
|---|---|---|
| gcariboni | Mapillary, panoramas of San Bernardino, October 2025 | CC BY-SA 4.0 |
| alexanderar | Mapillary, cantonal road, April 2021 | CC BY-SA 4.0 |
| Adrian Michael | [Bahnhof Mesocco](https://commons.wikimedia.org/wiki/File:Bahnhof_Mesocco.JPG), [Bernardino Kirche](https://commons.wikimedia.org/wiki/File:Bernardino_Kirche.jpg), [San Bernardino Kirchen](https://commons.wikimedia.org/wiki/File:San_Bernardino_Kirchen.JPG) | CC BY-SA 3.0 |
| Friedrich Böhringer | [Chiesa di San Bernardino da Siena 1](https://commons.wikimedia.org/wiki/File:Chiesa_di_San_Bernardino_da_Siena_(San_Bernardino)_1.JPG) | CC BY-SA 3.0 AT |
| Roland Zumbuehl | [B-Mesocco-Kath-Kirche](https://commons.wikimedia.org/wiki/File:B-Mesocco-Kath-Kirche.jpg) | CC BY 3.0 |
| Yiyi | [San Rocco (Mesocco) 01](https://commons.wikimedia.org/wiki/File:San_Rocco_(Mesocco)_01.jpg) | CC BY-SA 4.0 |
