# San Bernardino roads for Assetto Corsa

[Italiano](README.md) · **English** · [Dialett de Mesòcch](README.mesocco.md)

![The start in the station yard at Mesocco](immagini/01_partenza.jpg)

The cantonal roads of Val Calanca, the Mesolcina valley and the San Bernardino pass, in Graubünden, Switzerland: up to 66 km without a break, from the village square at the top
of Rossa to the lorry yard at Hinterrhein, through Grono, Lostallo, Soazza, Mesocco, San Bernardino and over the pass (2066 m). Everything is rebuilt from official surveys and
aerial photographs, with houses, walls and street lamps where they really are.

> **[Custom Shaders Patch](https://acstuff.club/patch/) is required.** Without it the tracks do not load correctly. Tested with version 0.2.11.

## Tracks

| Track | Length | Altitude | Folder | Download |
|---|---|---|---|---|
| Rossa – Hinterrhein | 66.1 km | 320 – 2066 m | `rossa_hinterrhein` | [rossa_hinterrhein.zip](https://github.com/MarcoPicoW/SanBe-/releases/latest/download/rossa_hinterrhein.zip) |
| Grono – San Bernardino Pass | 40.2 km | 320 – 2066 m | `grono_passo_san_bernardino` | in the same zip |
| Mesocco – Hinterrhein | 29.7 km | 766 – 2066 m | `mesocco_hinterrhein` | in the same zip |
| Grono – Rossa | 18.0 km | 336 – 1075 m | `grono_rossa` | in the same zip |
| San Bernardino – Hinterrhein | 15.6 km | 1608 – 2066 m | `san_bernardino_hinterrhein` | in the same zip |
| Mesocco – San Bernardino, with two shorter tracks | 14.8 km | 766 – 1632 m | `mesocco_san_bernardino` | [mesocco_san_bernardino.zip](https://github.com/MarcoPicoW/SanBe-/releases/latest/download/mesocco_san_bernardino.zip) |

Every track can be driven both ways, Uphill and Downhill. [All versions](https://github.com/MarcoPicoW/SanBe-/releases)

On the Releases page, download the zips listed in the table. The "Source code" files that GitHub adds and the "Code > Download ZIP" button do not contain the playable tracks.

## What you get

- **Timed sectors** of at most 5 km, each with a line on the road, a timing tent and a lit board that shows your time.
- **An invented race**, the "San Bernardino 90": start and finish arches, flags, signs along the road, hay bales where a side road is closed and a chicane in the village of Grono.
- **Parked cars** in real parking spaces, drawn again at every start: a space that is free on one run may be taken on the next.
- **Marker posts that break** and fly off without ruining your run; street lamps and Mesocco castle lit at night.
- Houses, walls, bridges and landmarks rebuilt one by one: the bridges of Arvigo and Buseno, the viaducts of the old railway, the churches, the hostel, the quarries and the lake on the pass.
- Mountains up to the real horizon, with snow on the high slopes.

These are roads for driving alone against the clock, in Hotlap or Practice: at the start they are too narrow for a race with many cars.

## Pictures

| | |
|---|---|
| ![The start at Rossa](immagini/rossa/01_partenza.jpg) The start at Rossa | ![Arvigo](immagini/rossa/02_arvigo.jpg) Arvigo |
| ![Buseno](immagini/rossa/03_buseno.jpg) Buseno | ![The hay bale chicane at Grono](immagini/rossa/04_chicane.jpg) The hay bale chicane at Grono |
| ![Lostallo, with the shrine of Venus](immagini/rossa/06_lostallo.jpg) Lostallo, with the shrine of Venus | ![The viaduct of the old railway before Soazza](immagini/rossa/07_viadotto.jpg) The viaduct of the old railway before Soazza |
| ![Mesocco castle](immagini/rossa/08_castello.jpg) Mesocco castle | ![The castle at night](immagini/rossa/09_castello_notte.jpg) The castle at night |
| ![The village of Mesocco](immagini/02_mesocco.jpg) The village of Mesocco | ![Mesocco at night, with the street lamps on](immagini/16_notte.jpg) Mesocco at night, with the street lamps on |
| ![The arch bridge before Pian San Giacomo](immagini/05_ponte.jpg) The arch bridge before Pian San Giacomo | ![The valley at Pian San Giacomo](immagini/06_valle.jpg) The valley at Pian San Giacomo |
| ![Pizzo Uccello on the way into San Bernardino](immagini/11_pizzo_uccello.jpg) Pizzo Uccello on the way into San Bernardino | ![The village of San Bernardino](immagini/12_san_bernardino.jpg) The village of San Bernardino |
| ![The hostel at San Bernardino](immagini/13_ostello.jpg) The hostel at San Bernardino | ![A timed sector on the pass, seen from the cockpit](immagini/rossa/05_settore.jpg) A timed sector on the pass, seen from the cockpit |
| ![The lake on the pass](immagini/rossa/10_lago.jpg) The lake on the pass | ![The start on the pass, by the old hostel](immagini/rossa/11_passo.jpg) The start on the pass, by the old hostel |
| ![Hinterrhein, the lorry yard](immagini/rossa/12_arrivo.jpg) Hinterrhein, the lorry yard | ![Parked cars, different at every start](immagini/17_posteggi.jpg) Parked cars, different at every start |

The pictures are screenshots from the game.

## Requirements

| | |
|---|---|
| Assetto Corsa (PC) | with [Content Manager](https://acstuff.club/app/), recommended |
| Custom Shaders Patch | required: parked cars, street lamps, marker posts, 3D grass and sector times depend on it |
| Disk space | about 2.5 GB for `rossa_hinterrhein.zip`, 2.0 GB for `mesocco_san_bernardino.zip` |
| Memory | 16 GB recommended |

## Installation

1. If an earlier version is installed, first delete its folders in `assettocorsa/content/tracks/`.
2. Drag the zip into Content Manager, or copy **all** the folders in the zip to `assettocorsa/content/tracks/`.
   The shorter tracks read their models from the main folder of their zip: they do not work on their own.
3. Choose the track, then Uphill or Downhill, and start a Hotlap or Practice session (answer Yes to the "circuit" warning).

The two zips do not depend on each other and do not interfere. More details in the file `README.txt` inside each zip.

## Settings in the game

They are in the game, among the Custom Shaders Patch settings.

| Setting | What it does |
|---|---|
| Parked cars, Occupied spaces | Cars in the parking spaces and share of spaces taken (default 50%) |
| Collisions | When off, you drive through the parked cars |
| Posts break when hit | Marker posts that break |

A hard crash into a parked car may invalidate the lap. If the game stutters, lower Occupied spaces.

## What is in the repo

```
strumenti/rossa.zip           scripts that generate the tracks of rossa_hinterrhein.zip
strumenti/crea_zip_rossa.py   checks those tracks and builds the zip: the models (2.5 GB) are only in the Releases
pista/                        exact content of mesocco_san_bernardino.zip
strumenti/crea_zip.py         checks the pista/ folder and builds the zip
strumenti/generatore.zip      scripts that generate the pista/ folder
strumenti/pulizia.zip         scripts of the corrections in version 1.0.0
strumenti/fase3.zip           scripts of version 1.1.0 and tools (pictures, measurements, in-game tests)
dati/case_schede.csv          sheet of the buildings between Mesocco and San Bernardino: type, floors, colours, source
immagini/                     pictures of this page
HANDOVER.md                   method for building other tracks (in Italian)
.github/workflows/release.yml publishes the zips for every new version
```

The `.kn5` and `.ai` files are stored with [Git LFS](https://git-lfs.com): install it before cloning.

## Publishing a version

1. Update `CHANGELOG.md`, commit and push.
2. Build the zip with `python strumenti/crea_zip_rossa.py FOLDER --pezzi DIR` and push the pieces to the temporary branch `consegna/v1.2.0`.
3. Create the tag and push it:

   ```
   git tag v1.2.0
   git push origin v1.2.0
   ```

GitHub puts the pieces back together, checks them, attaches the zips to the new Release and removes the temporary branch.

## Data sources

- © swisstopo: swissTLM3D, swissALTI3D, SWISSIMAGE, swissSURFACE3D, swissBUILDINGS3D
- Official cadastral survey, Canton of Graubünden, via geodienste.ch
- LiDAR vegetation height and forest mixture: NFI/LFI (FOEN, WSL)
- Federal Register of Buildings and Dwellings (FSO)
- © OpenStreetMap contributors ([ODbL](https://www.openstreetmap.org/copyright)): parking spaces, bus stops, paths, small objects
- Distant peaks, Copernicus DEM GLO-30: © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved
- Textures and models of stones, wood and plants: [Poly Haven](https://polyhaven.com) (CC0)
- Road signs: drawn after the Swiss road signs ordinance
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
