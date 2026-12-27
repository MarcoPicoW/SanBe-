# Mesocco – San Bernardino per Assetto Corsa

**Italiano** · [English](README.en.md) · [Dialett de Mesòcch](README.mesocco.md)

![La partenza sul piazzale della stazione di Mesocco](immagini/01_stazione_mesocco.jpg)

Strada cantonale da Mesocco a San Bernardino via Pian San Giacomo, da 766 a 1632 m di quota:
dal piazzale della stazione di Mesocco al distributore in fondo a San Bernardino.

## Immagini

| | |
|---|---|
| ![Il ciottolato di Mesocco](immagini/02_mesocco_ciottolato.jpg) Il ciottolato di Mesocco | ![La salita sopra Mesocco](immagini/03_salita.jpg) La salita sopra Mesocco |
| ![Il muro prima di Pian San Giacomo](immagini/04_muro.jpg) Il muro prima di Pian San Giacomo | ![Una curva nel bosco](immagini/05_curva.jpg) Una curva nel bosco |
| ![Il paese di San Bernardino](immagini/06_san_bernardino.jpg) Il paese di San Bernardino | ![Il torrente a San Bernardino](immagini/07_torrente.jpg) Il torrente a San Bernardino |
| ![La chiesa rotonda](immagini/08_chiesa.jpg) La chiesa rotonda | ![Il distributore dove finisce la salita](immagini/09_distributore.jpg) Il distributore dove finisce la salita |
| ![La partenza con il semaforo](immagini/10_partenza.jpg) La partenza con il semaforo | ![L'arrivo a Mesocco in discesa](immagini/11_arrivo.jpg) L'arrivo a Mesocco in discesa |

Le immagini sono calcolate dal modello 3D della pista, non sono schermate del gioco.

## Download

**[Scarica l'ultima versione](https://github.com/MarcoPicoW/SanBe-/releases/latest/download/mesocco_san_bernardino.zip)** · [Tutte le versioni](https://github.com/MarcoPicoW/SanBe-/releases)

Nelle Release va scaricato `mesocco_san_bernardino.zip`. I file "Source code" aggiunti da GitHub
e il pulsante "Code > Download ZIP" non contengono la pista giocabile.

## Installazione

1. Cancellare la vecchia cartella `assettocorsa/content/tracks/mesocco_san_bernardino`, se c'è.
2. Trascinare lo zip in Content Manager, oppure copiare la cartella `mesocco_san_bernardino`
   in `assettocorsa/content/tracks/`.
3. Scegliere il percorso e avviare in Practice, Hotlap o Race (avviso "circuit": rispondere Yes).

Altri dettagli (vegetazione, frecce di traiettoria, bordi) in [LEGGIMI.txt](pista/LEGGIMI.txt).

## Percorsi

| Percorso | Direzione | Lunghezza | Cartella |
|---|---|---|---|
| Mesocco – San Bernardino | salita | 14,8 km | principale |
| Mesocco – Pian San Giacomo | salita | 5,5 km | `mesocco_pian` |
| Pian San Giacomo – San Bernardino | salita | 9,2 km | `pian_sanbernardino` |
| San Bernardino – Mesocco | discesa | 14,8 km | `discesa` |
| San Bernardino – Pian San Giacomo | discesa | 9,2 km | `discesa_sanbernardino_pian` |
| Pian San Giacomo – Mesocco | discesa | 5,5 km | `discesa_pian_mesocco` |

Ogni percorso ha tre settori. Con Custom Shaders Patch i tempi compaiono sullo schermo, con la differenza dal proprio migliore.

## Struttura del repo

```
pista/                          contenuto esatto dello zip
  LEGGIMI.txt                   istruzioni per chi scarica
  mesocco_san_bernardino/       cartella della pista (struttura richiesta da Assetto Corsa)
    *.kn5                       modelli 3D: collisioni, terreno, strada, muri, case, paesi,
                                alberi, erba, percorsi
    models*.ini                 modelli caricati da ogni percorso
    ai/ data/ map.png           percorso principale
    <percorso>/                 ai, data e mappa degli altri percorsi
    ui/                         nomi, descrizioni e anteprime
    extension/                  configurazione Custom Shaders Patch
dati/case_schede.csv            scheda di ogni edificio: tipo, piani, colori, fonte
immagini/                       immagini di questa pagina
strumenti/crea_zip.py           controlla la pista e crea lo zip
strumenti/generatore.zip        script che generano la pista
strumenti/pulizia.zip           script che correggono la grafica della pista finita
HANDOVER.md                     metodo per creare altri circuiti
.github/workflows/release.yml   pubblica lo zip a ogni nuova versione
```

I file `.kn5` e `.ai` sono in [Git LFS](https://git-lfs.com): installarlo prima di clonare.

## Pubblicare una versione

1. Modificare i file in `pista/`, aggiornare `CHANGELOG.md`, fare commit e push.
2. Creare e inviare il tag:

   ```
   git tag v1.3.0
   git push origin v1.3.0
   ```

GitHub controlla la pista, crea lo zip e lo allega alla nuova Release.
Per provare lo zip in locale: `python strumenti/crea_zip.py` (risultato in `dist/`).

## Fonti dei dati

- © swisstopo: swissTLM3D, swissALTI3D, SWISSIMAGE, swissBUILDINGS3D
- Misurazione ufficiale, Cantone dei Grigioni, via geodienste.ch
- Altezza della vegetazione LiDAR e mescolanza della foresta: IFN/LFI (UFAM, WSL)
- Registro federale degli edifici (UST)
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
