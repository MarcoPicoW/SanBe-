MESOCCO - SAN BERNARDINO (Swiss cantonal road via Pian San Giacomo)

REQUIREMENTS
Custom Shaders Patch is required (tested with version 0.2.11). Without it the game does not load
the track correctly: parked cars, street lamps, breakable marker posts, sector times and
the start lights in practice all depend on it.
Disk space: about 2 GB. Memory: 16 GB recommended.

INSTALLATION
1. Delete the old folder assettocorsa/content/tracks/mesocco_san_bernardino, if there is one:
   otherwise the old routes stay in the list.
2. Drag the zip into Content Manager, or copy the three folders to assettocorsa/content/tracks/.
   Keep all three: the two shorter tracks read their 3D models from mesocco_san_bernardino.
3. Choose the track, then Uphill or Downhill, and start a Practice, Hotlap or Race session
   (answer Yes to the "circuit" warning).

TRACKS
Mesocco - San Bernardino            Uphill / Downhill   14.8 km
Mesocco - Pian San Giacomo          Uphill / Downhill    5.5 km
Pian San Giacomo - San Bernardino   Uphill / Downhill    9.2 km
In Mesocco you start and finish on the station square, in San Bernardino at the petrol station at the
far end of the village. Behind it there is a truck yard, free for burnouts after the finish.

SETTINGS
They are in the game, among the Custom Shaders Patch settings, and are shared by the three tracks.
Parked cars, Occupied spaces           cars in the parking spaces, drawn again at every start (default 50%)
Collisions                             if off, you drive through the parked cars
Posts break when hit                   marker posts that break and fly off
The parked cars are light models made for this track, without a brand.

IF THE GAME STUTTERS
1. Lower Occupied spaces or turn off Parked cars.
2. In the models*.ini files remove the block that loads natura_piante.kn5 (undergrowth), then erba.kn5
   (grass) and vegetazione.kn5, vegetazione_2.kn5 (nearby trees). Renumber the blocks that follow.
   Only the plants disappear.

RACING LINE ARROWS
data/ideal_line.ai keeps the ideal line under the ground, so the arrows are hidden.
Delete those files to get them back.

START AND SECTORS
Hotlap and Practice start 30 m before the line. In a race the lights are the game's own; in Hotlap and
Practice they come on when the car stops before the line. Each layout has three equal sectors: the time
appears on the screen, with the difference from your best with that car.

EDGES
An invisible barrier runs about 6 m from the asphalt, closer where there is a drop and further away
around squares and side roads.

DATA SOURCES
(c) swisstopo: swissTLM3D, swissALTI3D, SWISSIMAGE, swissBUILDINGS3D
Official cadastral survey, Canton of Graubuenden, via geodienste.ch
Vegetation height LiDAR and forest mix: NFI (FOEN, WSL)
Federal Register of Buildings (FSO)
(c) OpenStreetMap contributors, ODbL: parking spaces, bus stops, paths, small objects
Distant peaks, Copernicus DEM GLO-30: (c) DLR e.V. 2010-2014 and (c) Airbus Defence and Space GmbH
2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved
Textures and models of stones, wood and plants: Poly Haven (CC0)
Figure at the start: MakeHuman base body (CC0)

FACADE PHOTOGRAPHS (measurements, colours and layout only)
Mapillary, CC BY-SA 4.0: gcariboni (2025), alexanderar (2021)
Wikimedia Commons: Adrian Michael (Bahnhof Mesocco, Bernardino Kirche, San Bernardino Kirchen;
CC BY-SA 3.0), Friedrich Boehringer (Chiesa di San Bernardino da Siena 1; CC BY-SA 3.0 AT),
Roland Zumbuehl (B-Mesocco-Kath-Kirche; CC BY 3.0), Yiyi (San Rocco Mesocco 01; CC BY-SA 4.0)
The textures in paesi.kn5 are licensed CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/
