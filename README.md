# Mesocco – San Bernardino per Assetto Corsa

![Anteprima](pista/mesocco_san_bernardino/ui/preview.png)

Strada cantonale da Mesocco a San Bernardino via Pian San Giacomo, da 778 a 1620 m di quota.

## Download

**[Scarica l'ultima versione](https://github.com/MarcoPicoW/SanBe-/releases/latest/download/mesocco_san_bernardino.zip)** · [Tutte le versioni](https://github.com/MarcoPicoW/SanBe-/releases)

Nelle Release va scaricato `mesocco_san_bernardino.zip`. I file "Source code" aggiunti da GitHub
e il pulsante "Code > Download ZIP" non contengono la pista giocabile.

## Installazione

1. Trascinare lo zip in Content Manager, oppure copiare la cartella `mesocco_san_bernardino`
   in `assettocorsa/content/tracks/`.
2. Scegliere il percorso e avviare in Practice, Hotlap o Race (avviso "circuit": rispondere Yes).

Altri dettagli (vegetazione, frecce di traiettoria, bordi) in [LEGGIMI.txt](pista/LEGGIMI.txt).

## Percorsi

| Percorso | Direzione | Lunghezza | Cartella |
|---|---|---|---|
| Mesocco – San Bernardino | salita | 14,3 km | principale |
| Mesocco – Pian San Giacomo | salita | 5,3 km | `mesocco_pian` |
| Pian San Giacomo – San Bernardino | salita | 9,0 km | `pian_sanbernardino` |
| San Bernardino – Mesocco | discesa | 14,3 km | `discesa` |
| San Bernardino – Pian San Giacomo | discesa | 9,0 km | `discesa_sanbernardino_pian` |
| Pian San Giacomo – Mesocco | discesa | 5,3 km | `discesa_pian_mesocco` |

## Struttura del repo

```
pista/                          contenuto esatto dello zip
  LEGGIMI.txt                   istruzioni per chi scarica
  mesocco_san_bernardino/       cartella della pista (struttura richiesta da Assetto Corsa)
    *.kn5                       modelli 3D: terreno e collisioni, strada con muri e case,
                                vegetazione, percorsi
    models*.ini                 modelli caricati da ogni percorso
    ai/ data/ map.png           percorso principale
    <percorso>/                 ai, data e mappa degli altri percorsi
    ui/                         nomi, descrizioni e anteprime
    extension/                  configurazione Custom Shaders Patch
dati/case_schede.csv            scheda di ogni edificio: tipo, piani, colori, fonte
strumenti/crea_zip.py           controlla la pista e crea lo zip
.github/workflows/release.yml   pubblica lo zip a ogni nuova versione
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
- Foto di Wikimedia Commons, guardate solo come riferimento per i colori delle facciate
