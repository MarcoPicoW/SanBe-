# Handover: costruire un altro circuito con lo stesso metodo

Questo documento spiega come è stata fatta la pista Mesocco – San Bernardino, per chi vuole
rifare un'altra strada vera in Assetto Corsa partendo da dati pubblici.

## L'idea

La pista non è modellata a mano. È generata da script Python che leggono dati geografici ufficiali
(asse stradale, terreno, foto aeree, edifici) e scrivono direttamente i file del gioco.
Il lavoro manuale resta per i luoghi riconoscibili: stazione, chiese, distributore, facciate.

Per un'altra strada cambiano i dati e le schede fatte a mano, non il procedimento.

## Cosa c'è in questo repo e cosa no

| Nel repo | Non nel repo |
|---|---|
| Pista finita (`pista/`) | Dati geografici originali (si scaricano dalle fonti qui sotto) |
| Script che generano la pista (`strumenti/generatore.zip`) | Programma per scaricare e convertire i dati |
| Script che correggono la grafica della pista finita (`strumenti/pulizia.zip`) | |
| Scheda di ogni edificio (`dati/case_schede.csv`) | Fotografie originali delle case |
| Controllo e zip (`strumenti/crea_zip.py`) | Texture sorgente in PNG |
| Pubblicazione automatica (`.github/workflows/release.yml`) | |

Gli script sono quelli usati per questa pista, con coordinate e schede di Mesocco e San Bernardino.
Per un'altra strada si parte da lì: si preparano i dati nel formato descritto nel `README.md` dentro lo zip
e si rifanno le schede. Non partono senza i dati.

## Dati di partenza

| Serve per | Fonte usata qui | Fuori dalla Svizzera |
|---|---|---|
| Asse della strada | swissTLM3D | Dati stradali nazionali, OpenStreetMap |
| Quote | swissALTI3D | Modello del terreno LiDAR nazionale, passo 1 m o meno |
| Colori del terreno, tetti, asfalti | SWISSIMAGE (10 cm) | Ortofoto nazionali |
| Forma di case e tetti | swissBUILDINGS3D | Modelli LoD2, oppure altezze stimate |
| Bordi strada, muri, marciapiedi | Misurazione ufficiale (geodienste.ch) | Catasto, dove è aperto |
| Piani e uso degli edifici | Registro federale degli edifici | Registri locali |
| Alberi | Altezza della vegetazione LiDAR, mescolanza della foresta (LFI/WSL) | Modello di superficie meno terreno |
| Facciate | Mapillary, Wikimedia Commons | Le stesse, oppure foto proprie |

Prima di iniziare controllare la licenza di ogni fonte. Google Maps e Street View non vanno usati
per ricavare texture o geometria: le condizioni d'uso non lo permettono.

La qualità della pista dipende soprattutto dalle quote. Se il modello del terreno ha un passo
di 5 m o più, la strada va lisciata molto e la sensazione di guida peggiora.

## Programmi

- Python con numpy, scipy, shapely, trimesh, OpenCV, Pillow e quicktex (compressione DDS)
- pycolmap per ricostruire la posizione delle fotografie
- Blender (modulo `bpy`) per disegnare foglie e rami e per le immagini di controllo
- Content Manager e Custom Shaders Patch per provare la pista
- Git LFS per i file `.kn5` e `.ai`

Per una resa migliore nel gioco: Pure o Sol con Weather FX, Grass FX ed Extra FX attivi in Custom Shaders Patch,
filtro anisotropico 16x e DLAA o MSAA 4x.

## Procedimento

### 1. Coordinate

- Scegliere un'origine locale vicino al centro della strada e sottrarla a tutto. Qui: LV95
  2736200 / 1143200, quota 1200 m. Senza origine locale i numeri sono troppo grandi per i float
  a 32 bit e i modelli tremano.
- Tenere x = est, y = nord, z = alto negli script. In Assetto Corsa diventa `(x, z, -y)`.

### 2. Strada

È la parte che conta di più per la guida: va finita prima di tutto il resto.

1. Lisciare l'asse con una spline penalizzata, senza tagliare le curve, e ricampionarlo ogni 0,5 m.
2. Leggere le quote su sezioni trasversali e ricavare altezza al centro e pendenza trasversale.
3. Scartare i punti sbagliati (ponti, alberi, auto) prima di lisciare il profilo.
4. Prendere le larghezze a sinistra e a destra dal catasto, non un valore fisso.
5. Creare una griglia fitta per le collisioni e una mesh separata per la parte visibile.

Controllo: con una linea di raggi verso il basso lungo tutta la strada non devono esserci buchi,
gradini o normali rovesciate. Qui i raggi coprono da -1 a +1 m dalla linea di guida.

### 3. Superfici

I nomi delle mesh di collisione iniziano con un numero seguito dalla chiave di `surfaces.ini`:
`1ROAD_000`, `1WALL_...`. Superfici usate qui:

| Chiave | Attrito | Uso |
|---|---|---|
| `ROAD` | 0,97 | Asfalto |
| `CIOTTOLI` | 0,93 | Ciottolato, con vibrazione leggera |
| `BANCHINA` | 0,80 | Bordo della strada |
| `GRASS` | 0,60 | Prato |

`1WALL` è una chiave del gioco e non va messa in `surfaces.ini`.

### 4. Terreno

- Usare il modello del terreno con l'ortofoto come colore e texture ripetute per il dettaglio
  vicino (shader `ksMultilayer`).
- Abbassare il terreno sotto la strada e cucirlo ai bordi, altrimenti spunta dall'asfalto.

### 5. Muri e oggetti

- Dare a ogni muro uno spessore reale e un fondo sotto il terreno: un muro a una sola faccia
  sparisce da dietro e lascia buchi alla base.
- Ogni muro visibile vicino alla strada deve avere anche la collisione.
- Texture grandi (qui almeno 16 x 4 m) e punto di partenza diverso per ogni muro, per evitare
  ripetizioni.

### 6. Vegetazione

- Fino a 20 m dalla strada: modelli 3D. Da 20 a 200 m: piante in 2D. Oltre: solo terreno.
- Preparare molte varianti e distribuirle con posizione, altezza e tipo presi dai dati.

### 7. Edifici

1. Forma, falde e altezze dal modello ufficiale.
2. Colore del tetto dall'ortofoto.
3. Tipo e piani dal registro degli edifici.
4. Facciate: le fotografie servono per misurare, non come texture. Trovare la posizione della macchina
   fotografica sul modello delle case, raddrizzare la parete e leggere aperture, colori e materiali.
5. Disegnare la skin da quelle misure: intonaco, pietre, zoccolo, cornici, insegne, crepe e colature.
   Una foto incollata sul muro resta sfocata da vicino e ha ombre, auto e persone stampate dentro.
6. Lati senza foto: intonaco e finestre della stessa casa.

Le aperture delle case fotografate e di quelle entro 4 m dalla strada sono in rilievo. Per ogni facciata c'è una scheda
con le aperture in metri (sinistra, destra, basso, alto), il tipo (finestra, imposta chiusa,
inferriata, porta) e i colori. Lo script taglia i buchi nella parete e aggiunge vetri, telai,
davanzali, imposte e porte.

Per leggere le misure conviene stampare ogni facciata con sopra una griglia di 1 m.

### 8. File del gioco

I `.kn5` sono scritti direttamente (versione 5): intestazione `sc6969`, texture DDS, materiali,
albero dei nodi. Regole che hanno evitato problemi:

- Al massimo 65535 vertici per mesh, perché gli indici sono a 16 bit.
- Texture DXT1 per i materiali opachi e DXT5 per quelli con trasparenza, con tutte le mipmap.
- Mesh divise per zona, così il gioco disegna solo quelle vicine.
- Più file `.kn5` divisi per tema, elencati in `models.ini`. Qui ognuno resta sotto 190 MB.
- Vetri con `ksPerPixelReflection`, foglie con `ksPerPixelAT`.

In alternativa si può esportare un FBX e convertirlo con ksEditor.

### 9. Percorsi

Un percorso per ogni variante (completo, metà, discesa). Ognuno ha:

- `models_<nome>.ini`, cartella `<nome>/` con `ai/`, `data/` e `map.png`, cartella `ui/<nome>/`
- un piccolo `.kn5` con i punti `AC_START_n`, `AC_PIT_n`, `AC_HOTLAP_START_0`, `AC_TIME_n_L/R`,
  `AC_AB_START_L/R` e `AC_AB_FINISH_L/R`

Il portale di partenza sta circa 9 m dopo la linea, così le prime auto vedono il semaforo. In gara lo
comanda `data/semaphore.ini` (oggetti `AC_SEMAPHORE_RED_n` e `AC_SEMAPHORE_GREEN_1`). In Practice e Hotlap
lo comanda `extension/partenza.lua` di Custom Shaders Patch, che nasconde anche la squadra ai box.

Sulle piste da A a B il gioco non mostra i tempi dei settori, anche con i punti `AC_TIME_n` al loro posto.
Li misura e li scrive sullo schermo `extension/settori.lua`, con le stesse linee.

La linea AI si calcola con la traiettoria di curvatura minima dentro i bordi, poi le velocità
con limiti di aderenza, accelerazione e frenata. Vale la pena scrivere `fast_lane.ai`
completa di griglia di ricerca, copiando la struttura da una pista originale.

### 10. Controlli prima di pubblicare

- Strada senza buchi né ostacoli su tutta la lunghezza
- Punti di partenza circa 1 m sopra la strada, orientati nel verso di marcia
- Linea AI che non attraversa muri
- Spazio attorno alle auto in griglia (qui almeno 2,2 m)
- Viste calcolate dagli stessi punti delle fotografie, messe a fianco della foto
- Giro completo nel gioco, in salita e in discesa

## Errori da non ripetere

| Problema | Causa | Soluzione |
|---|---|---|
| Si passa attraverso i muri | Muro visibile senza collisione | Creare la collisione dalla stessa linea del muro |
| Buchi alla base dei muri | Muro appoggiato al terreno | Farlo scendere sotto il terreno |
| Muri e case tutti uguali | Poche texture piccole | Texture grandi e una scheda per ogni edificio |
| Ciottolato nei punti sbagliati | Posato a zone indicative | Ricavarlo dalla foto aerea |
| Facciate sfocate da vicino | Foto usata come texture | Ridisegnare la skin con le misure della foto |
| Passaggi finti tra asfalti | Sfumatura ovunque | Taglio netto tra vecchio e nuovo, sfumatura solo dove c'è |
| Nel gioco si vede la versione vecchia | Zip vecchio o cartella precedente rimasta | Cancellare la cartella della pista prima di installare |
| Release senza note | Titolo del changelog diverso dal tag | Usare lo stesso nome, per esempio `## v0.9.99` |

## Riusare questo repo come modello

1. Copiare `strumenti/`, `.github/`, `.gitattributes` e `.gitignore`.
2. Cambiare il nome `mesocco_san_bernardino` in `strumenti/crea_zip.py` e in
   `.github/workflows/release.yml`.
3. Mettere la nuova pista in `pista/<nome_pista>/`, con `pista/LEGGIMI.txt`.
4. Installare Git LFS prima del primo commit.
5. Provare con `python strumenti/crea_zip.py`.
6. Aggiornare `CHANGELOG.md`, fare commit e push, poi creare il tag `v*`: GitHub pubblica lo zip.

## Ordine di lavoro consigliato

1. Strada con collisioni, terreno grezzo e linea AI: provarla nel gioco.
2. Muri e guardrail con collisione.
3. Superfici e asfalti.
4. Vegetazione.
5. Case con forma e tetti veri.
6. Facciate e luoghi riconoscibili.

Conviene partire con un tratto di 1-2 km fino al punto 3, poi estendere alla strada intera.

## Licenze

- Le texture delle facciate (`paesi.kn5`) sono CC BY-SA 4.0: chi le riusa deve citare la fonte
  e gli autori delle foto di riferimento elencati nel [README](README.md), e mantenere la stessa licenza.
- I dati geografici richiedono la citazione della fonte: vedi il README.
- Per il resto della pista il repo non contiene una licenza: chiedere all'autore prima di riusarne
  i file.
- La figura alla partenza deriva dal corpo base di MakeHuman, con licenza CC0.
- Marchi e loghi vanno tolti dalle facciate.
