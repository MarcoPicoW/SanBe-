# Mesocco – San Bernardino per Assetto Corsa

**Italiano** · [English](README.en.md) · [Dialett de Mesòcch](README.mesocco.md)

![La partenza sul piazzale della stazione di Mesocco](immagini/01_partenza.jpg)

Strada cantonale da Mesocco a San Bernardino via Pian San Giacomo, nei Grigioni, da 766 a 1632 m di quota: 14,8 km dal piazzale della stazione di Mesocco al
distributore in fondo a San Bernardino. Tutta la strada è ricostruita da rilievi e foto aeree ufficiali, con le case, i muri e i lampioni dove sono davvero.

> **Serve [Custom Shaders Patch](https://acstuff.club/patch/).** Senza, la pista non si carica correttamente. Provata con la versione 0.2.11.

## Che cosa c'è

- **Tre circuiti**, ognuno in salita (Uphill) e in discesa (Downhill), con semaforo di partenza e tre settori cronometrati.
- **Auto parcheggiate** in 304 posti veri, sorteggiati a ogni partenza: un posteggio libero al primo giro può essere occupato al secondo.
- **Paracarri che si spaccano** e volano via senza rovinare la corsa, **104 lampioni** accesi di notte, piazzale dei camion per le sgommate dopo l'arrivo.
- Case, muri, ponti e luoghi riconoscibili rifatti da foto: ostello, chiese, stazione, distributore, ponte ad arco di Pian San Giacomo.
- Montagne fino all'orizzonte vero, con la neve in alto.

## Immagini

| | |
|---|---|
| ![Mesocco](immagini/02_mesocco.jpg) Mesocco | ![Un tornante con le lastre di pietra](immagini/03_tornante.jpg) Un tornante con le lastre di pietra |
| ![Il muro inclinato sopra Mesocco](immagini/04_muro.jpg) Il muro inclinato sopra Mesocco | ![Il ponte ad arco prima di Pian San Giacomo](immagini/05_ponte.jpg) Il ponte ad arco prima di Pian San Giacomo |
| ![La valle di Pian San Giacomo](immagini/06_valle.jpg) La valle di Pian San Giacomo | ![La fattoria a Pian San Giacomo](immagini/07_fattoria.jpg) La fattoria a Pian San Giacomo |
| ![La casa con il garage nel muro](immagini/10_garage.jpg) La casa con il garage nel muro | ![Scarpata di massi e ringhiera svizzera](immagini/09_massi.jpg) Scarpata di massi e ringhiera svizzera |
| ![Il Pizzo Uccello entrando a San Bernardino](immagini/11_pizzo_uccello.jpg) Il Pizzo Uccello entrando a San Bernardino | ![Il paese di San Bernardino](immagini/12_san_bernardino.jpg) Il paese di San Bernardino |
| ![L'ostello di San Bernardino](immagini/13_ostello.jpg) L'ostello di San Bernardino | ![L'arrivo al distributore](immagini/14_arrivo.jpg) L'arrivo al distributore |
| ![Il piazzale dei camion, per le sgommate](immagini/15_piazzale.jpg) Il piazzale dei camion, per le sgommate | ![Mesocco di notte, con i lampioni accesi](immagini/16_notte.jpg) Mesocco di notte, con i lampioni accesi |
| ![Auto posteggiate, diverse a ogni partenza](immagini/17_posteggi.jpg) Auto posteggiate, diverse a ogni partenza | |

Le immagini sono schermate del gioco.

## Download

**[Scarica l'ultima versione](https://github.com/MarcoPicoW/SanBe-/releases/latest/download/mesocco_san_bernardino.zip)** · [Tutte le versioni](https://github.com/MarcoPicoW/SanBe-/releases)

Nelle Release va scaricato `mesocco_san_bernardino.zip`. I file "Source code" aggiunti da GitHub
e il pulsante "Code > Download ZIP" non contengono la pista giocabile.

## Che cosa serve

| | |
|---|---|
| Assetto Corsa (PC) | con [Content Manager](https://acstuff.club/app/), consigliato |
| Custom Shaders Patch | obbligatoria: auto parcheggiate, lampioni, paracarri, erba 3D e tempi dei settori dipendono da lei |
| Spazio su disco | circa 2,0 GB |
| Memoria | 16 GB consigliati |

## Installazione

1. Cancellare la vecchia cartella `assettocorsa/content/tracks/mesocco_san_bernardino`, se c'è: altrimenti nel menu restano i percorsi vecchi.
2. Trascinare lo zip in Content Manager, oppure copiare **tutte e tre** le cartelle in `assettocorsa/content/tracks/`.
   I due circuiti corti leggono i modelli dalla cartella `mesocco_san_bernardino`: da soli non funzionano.
3. Scegliere il circuito, poi Uphill o Downhill, e avviare in Practice, Hotlap o Race (avviso "circuit": rispondere Yes).

Altri dettagli in [LEGGIMI.txt](pista/LEGGIMI.txt), in inglese in [README.txt](pista/README.txt).

## Circuiti

| Circuito | Lunghezza | Quota | Cartella |
|---|---|---|---|
| Mesocco – San Bernardino | 14,8 km | 766 – 1632 m | `mesocco_san_bernardino` |
| Mesocco – Pian San Giacomo | 5,5 km | 766 – 1169 m | `mesocco_pian_san_giacomo` |
| Pian San Giacomo – San Bernardino | 9,2 km | 1169 – 1632 m | `pian_san_giacomo_san_bernardino` |

Ogni circuito si guida in salita e in discesa. I tempi dei tre settori compaiono sullo schermo, con la differenza dal proprio migliore.

## Impostazioni nel gioco

Si trovano nel gioco fra le impostazioni di Custom Shaders Patch, in inglese, e valgono per tutti e tre i circuiti.

| Voce | Che cosa fa |
|---|---|
| Parked cars, Occupied spaces | Auto nei posteggi e percentuale di posti occupati (di serie 50 %) |
| Collisions | Se è spento, si passa attraverso le auto posteggiate |
| Posts break when hit | Paracarri che si spaccano |

Un urto forte contro un'auto posteggiata può annullare il giro. Se il gioco va a scatti, abbassare Occupied spaces.

## Struttura del repo

```
pista/                              contenuto esatto dello zip
  LEGGIMI.txt, README.txt           istruzioni per chi scarica, in italiano e in inglese
  mesocco_san_bernardino/           circuito intero e tutti i modelli 3D
    *.kn5                           collisioni, terreno, strada, muri, case, paesi, piante, montagne
    models*.ini                     modelli caricati da ogni percorso
    ai/ data/ map.png discesa/      linea dei piloti, dati e mappa di Uphill e Downhill
    ui/                             nomi, descrizioni e anteprime
    extension/                      configurazione e script di Custom Shaders Patch
  mesocco_pian_san_giacomo/         circuito corto: usa i modelli della cartella principale
  pian_san_giacomo_san_bernardino/  circuito corto: usa i modelli della cartella principale
dati/case_schede.csv                scheda di ogni edificio: tipo, piani, colori, fonte
immagini/                           immagini di questa pagina
strumenti/crea_zip.py               controlla la pista e crea lo zip
strumenti/generatore.zip            script che generano la pista
strumenti/pulizia.zip               script delle correzioni della versione 1.0.0
strumenti/fase3.zip                 script della versione 1.1.0 e attrezzi (immagini, misure, prove nel gioco)
HANDOVER.md                         metodo per creare altri circuiti
.github/workflows/release.yml       pubblica lo zip a ogni nuova versione
```

I file `.kn5` e `.ai` sono in [Git LFS](https://git-lfs.com): installarlo prima di clonare.

## Pubblicare una versione

1. Modificare i file in `pista/`, aggiornare `CHANGELOG.md`, fare commit e push.
2. Creare e inviare il tag:

   ```
   git tag v1.2.0
   git push origin v1.2.0
   ```

GitHub controlla la pista, crea lo zip e lo allega alla nuova Release.
Per provare lo zip in locale: `python strumenti/crea_zip.py` (risultato in `dist/`).

## Fonti dei dati

- © swisstopo: swissTLM3D, swissALTI3D, SWISSIMAGE, swissBUILDINGS3D
- Misurazione ufficiale, Cantone dei Grigioni, via geodienste.ch
- Altezza della vegetazione LiDAR e mescolanza della foresta: IFN/LFI (UFAM, WSL)
- Registro federale degli edifici (UST)
- © OpenStreetMap contributors ([ODbL](https://www.openstreetmap.org/copyright)): posteggi, fermate, sentieri, oggetti piccoli
- Cime lontane, Copernicus DEM GLO-30: © DLR e.V. 2010-2014 and © Airbus Defence and Space GmbH 2014-2018 provided under COPERNICUS by the European Union and ESA; all rights reserved
- Texture e modelli di pietre, legni e piante: [Poly Haven](https://polyhaven.com) (CC0)
- Segnali stradali: disegni secondo l'ordinanza svizzera sulla segnaletica (OSStr)
- Figura alla partenza: corpo base di MakeHuman (CC0), vestito e messo in posa per questa pista

## Fotografie usate come riferimento

Le texture delle facciate, delle chiese e della stazione (`paesi.kn5`) sono disegnate: dalle fotografie
con licenza libera elencate qui vengono solo misure, colori e disposizione. Le texture sono distribuite con licenza
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.it).

| Autore | Fotografie | Licenza |
|---|---|---|
| gcariboni | Mapillary, panorami di San Bernardino, ottobre 2025 | CC BY-SA 4.0 |
| alexanderar | Mapillary, strada cantonale, aprile 2021 | CC BY-SA 4.0 |
| Adrian Michael | [Bahnhof Mesocco](https://commons.wikimedia.org/wiki/File:Bahnhof_Mesocco.JPG), [Bernardino Kirche](https://commons.wikimedia.org/wiki/File:Bernardino_Kirche.jpg), [San Bernardino Kirchen](https://commons.wikimedia.org/wiki/File:San_Bernardino_Kirchen.JPG) | CC BY-SA 3.0 |
| Friedrich Böhringer | [Chiesa di San Bernardino da Siena 1](https://commons.wikimedia.org/wiki/File:Chiesa_di_San_Bernardino_da_Siena_(San_Bernardino)_1.JPG) | CC BY-SA 3.0 AT |
| Roland Zumbuehl | [B-Mesocco-Kath-Kirche](https://commons.wikimedia.org/wiki/File:B-Mesocco-Kath-Kirche.jpg) | CC BY 3.0 |
| Yiyi | [San Rocco (Mesocco) 01](https://commons.wikimedia.org/wiki/File:San_Rocco_(Mesocco)_01.jpg) | CC BY-SA 4.0 |
