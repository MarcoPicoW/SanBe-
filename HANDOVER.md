# Handover: costruire un altro circuito con lo stesso metodo

Questo documento spiega come sono state fatte le strade del San Bernardino, partendo dal tratto Mesocco – San Bernardino, per chi vuole rifare un'altra
strada vera in Assetto Corsa partendo da dati pubblici. Raccoglie fonti, programmi, metodo, errori già fatti e consigli.

| Parte | Contenuto |
|---|---|
| [1. Prima di cominciare](#1-prima-di-cominciare) | L'idea, che cosa c'è nel repo, fonti, programmi |
| [2. Costruire la pista](#2-costruire-la-pista) | Coordinate, strada, terreno, muri, case, piante, file del gioco |
| [3. Farla vivere](#3-farla-vivere-custom-shaders-patch) | Custom Shaders Patch: auto parcheggiate, paracarri, lampioni, tempi |
| [4. Correggere una pista finita](#4-correggere-una-pista-finita) | Moduli che modificano i file del gioco senza rigenerare tutto |
| [5. Controllare](#5-controllare) | Immagini, misure, prove automatiche nel gioco |
| [6. Pubblicare](#6-pubblicare) | Circuiti, zip, GitHub, licenze |
| [7. Consigli ed errori](#7-consigli-ed-errori-da-non-ripetere) | Ordine di lavoro, errori con causa, prevenzione e rimedio, lavorare con più agenti |

# 1. Prima di cominciare

## L'idea

La pista non è modellata a mano. È generata da script Python che leggono dati geografici ufficiali (asse stradale,
terreno, foto aeree, edifici) e scrivono direttamente i file del gioco. Il lavoro manuale resta per i luoghi
riconoscibili: stazione, chiese, distributore, ostello, ponti, facciate.

Per un'altra strada cambiano i dati e le schede fatte a mano, non il procedimento.

## Cosa c'è in questo repo e cosa no

| Nel repo | Non nel repo |
|---|---|
| Script che generano il tratto Mesocco – San Bernardino (`strumenti/generatore.zip`) e il resto della strada (`strumenti/rossa.zip`) | Pista finita: circa 3 GB, si scarica dalle [Release](https://github.com/MarcoPicoW/SanBe-/releases) |
| Scheda di ogni edificio fra Mesocco e San Bernardino (`dati/case_schede.csv`) | Dati geografici originali (si scaricano dalle fonti qui sotto) e programma per scaricarli e convertirli |
| Script che correggono la pista finita: versione 1.0.0 (`strumenti/pulizia.zip`) e 1.1.0 (`strumenti/fase3.zip`), con gli attrezzi per leggere e scrivere i `.kn5`, fare immagini e misure | Fotografie originali delle case |
| Controllo dei circuiti e zip (`strumenti/crea_zip_rossa.py`) | Script del traffico, provato e tolto (in `strumenti/fase3.zip`, vedi parte 3) |
| Pubblicazione automatica (`.github/workflows/release.yml`) | Texture sorgente in PNG |

Gli script sono quelli usati per questa pista, con coordinate e schede di Mesocco e San Bernardino. Per un'altra strada
si parte da lì: si preparano i dati nel formato descritto nel `README.md` dentro lo zip e si rifanno le schede.
Non partono senza i dati.

## Fonti

Prima di usare una fonte leggere la sua licenza e segnarsi come va citata: alla fine vanno scritte tutte nel README e nelle
istruzioni della pista.

### Dati geografici

| Serve per | Fonte usata qui | Dove si prende | Fuori dalla Svizzera |
|---|---|---|---|
| Asse della strada, torrenti | swissTLM3D (swisstopo) | [catalogo](https://data.geo.admin.ch/api/stac/v0.9/collections/ch.swisstopo.swisstlm3d) | Dati stradali nazionali, OpenStreetMap |
| Quote della strada e del terreno | swissALTI3D, passo 0,5 o 2 m (swisstopo) | [catalogo](https://data.geo.admin.ch/api/stac/v0.9/collections/ch.swisstopo.swissalti3d) | Modello LiDAR nazionale, passo 1 m o meno |
| Colori del terreno, tetti, asfalti, righe, muri, lampioni, posteggi | SWISSIMAGE, 10 cm (swisstopo) | [catalogo](https://data.geo.admin.ch/api/stac/v0.9/collections/ch.swisstopo.swissimage-dop10), oppure a riquadri: `https://wmts.geo.admin.ch/1.0.0/ch.swisstopo.swissimage/default/current/3857/20/{x}/{y}.jpeg` (a zoom 20 un punto vale circa 10 cm) | Ortofoto nazionali o regionali |
| Forma di case e tetti | swissBUILDINGS3D 2 (swisstopo) | [catalogo](https://data.geo.admin.ch/api/stac/v1/collections/ch.swisstopo.swissbuildings3d_2) | Modelli LoD2, oppure altezze stimate |
| Bordi strada, muri, marciapiedi | Misurazione ufficiale | geodienste.ch (l'accesso dipende dal Cantone) | Catasto, dove è aperto |
| Piani e uso degli edifici | Registro federale degli edifici e delle abitazioni (UST) | sito dell'Ufficio federale di statistica | Registri locali |
| Alberi: posizione e altezza | Modello LiDAR dell'altezza della vegetazione (IFN/LFI, WSL) | [opendata.swiss](https://opendata.swiss/en/dataset/vegetation-height-model-lidar-nfi) (CC BY 4.0) | Modello di superficie meno modello del terreno |
| Oggetti piccoli: posteggi, fermate, panchine, idranti, fontane, segnali | OpenStreetMap | Overpass API, per esempio da overpass-turbo.eu (ODbL) | Lo stesso |
| Cime lontane, oltre il riquadro nazionale | Copernicus DEM GLO-30, passo 30 m (ESA) | [registro AWS](https://registry.opendata.aws/copernicus-dem/) | Lo stesso, copre tutto il mondo |

I dati swisstopo sono liberi anche per uso commerciale: basta citare «© swisstopo»
([condizioni](https://www.swisstopo.admin.ch/en/orthoimage-swissimage-10)). Per OpenStreetMap va scritto «© OpenStreetMap contributors» e
i dati derivati restano sotto ODbL.

Google Maps, Street View, Apple Maps e simili non vanno usati per ricavare texture o geometria: le condizioni d'uso non lo
permettono. Qui sono servite solo per guardare se una cosa esiste (un muro, un guardrail, un cartello) quando la foto aerea non bastava.
Una foto propria, o scattata da un amico, risolve quasi sempre il dubbio.

### Texture, modelli e fotografie

| Serve per | Fonte | Licenza |
|---|---|---|
| Pietra, cemento, intonaco, asfalto, terra, corteccia, con rilievo | [Poly Haven](https://polyhaven.com) | CC0 |
| Rocce, arbusti, felci, tronchi, panchine, lampioni in 3D | [Poly Haven](https://polyhaven.com) | CC0 |
| Facciate: misure, colori, disposizione | Mapillary, Wikimedia Commons | CC BY-SA, da citare autore per autore |
| Segnali stradali svizzeri | Disegni ufficiali dei segnali, da Wikimedia Commons | Controllare file per file |
| Edifici particolari (ostello, stazione, chiese) | Foto sui siti ufficiali e turistici, solo da guardare | Non si copiano: servono per misurare e capire |
| Figura alla partenza | [MakeHuman](https://github.com/makehumancommunity/makehuman) | CC0 |

### Documentazione su Assetto Corsa

- [Wiki di Custom Shaders Patch](https://github.com/ac-custom-shaders-patch/acc-extension-config/wiki): luci, erba 3D, materiali, configurazione delle piste.
- [Fisica estesa per le piste](https://cup.acstuff.club/docs/csp/tracks/enabling-extended-physics) e
  [le sue opzioni](https://cup.acstuff.club/docs/csp/tracks/general-extended-physics-options): serve per auto e oggetti che si muovono e urtano.
- La libreria Lua di Custom Shaders Patch è documentata nei file installati: `assettocorsa/extension/internal/lua-sdk/ac_track_script/lib.lua`
  (script della pista) e `ac_apps/lib.lua` (applicazioni). È la fonte più affidabile, perché corrisponde alla versione che si usa.
- Guide generali: [Track modding di hagn99](https://www.sites.google.com/site/hagn99/assettocorsa/modding/tracks),
  [discussione su AssettoCorsaMods](https://www.assettocorsamods.net/goto/post?id=1353).
- Le piste originali installate con il gioco sono il miglior esempio: `surfaces.ini`, `models.ini`, `cameras.ini`, valori dei materiali.
  Si possono leggere, non ridistribuire.

La qualità della pista dipende soprattutto dalle quote. Se il modello del terreno ha un passo di 5 m o più, la strada va
lisciata molto e la sensazione di guida peggiora.

## Programmi e computer

- Python 3 con numpy, scipy, shapely, trimesh, OpenCV e Pillow. Per il generatore anche quicktex (compressione DDS), per gli attrezzi
  anche moderngl (immagini), embreex (raggi, per misurare buchi e collisioni) e numba.
- pycolmap per ricostruire la posizione delle fotografie.
- Blender (modulo `bpy`) per disegnare foglie e rami.
- Assetto Corsa, Content Manager e Custom Shaders Patch per provare la pista.
- Un interprete Lua per provare gli script fuori dal gioco (qui `texlua`, che arriva con MiKTeX).

Il generatore ha girato su Linux con 8 GB di memoria. Le correzioni e le prove su un portatile Windows con 16 GB, 8 core e grafica
integrata: basta, se si lavora a riquadri e non si caricano tutti i modelli insieme.


# 2. Costruire la pista

## Coordinate

- Scegliere un'origine locale vicino al centro della strada e sottrarla a tutto. Qui: LV95 2736200 / 1143200, quota 1200 m.
  Senza origine locale i numeri sono troppo grandi per i float a 32 bit e i modelli tremano.
- Tenere x = est, y = nord, z = alto negli script. In Assetto Corsa diventa `(x, z, -y)`: x = est, y = alto, z = sud.
- Usare una sola misura lungo la strada, in metri dalla partenza, e una laterale (positiva a sinistra salendo). Tutti gli elenchi, i difetti
  e le richieste si scrivono così: «s 4735, lato destro». Chi guida ragiona in chilometri: scrivere subito la formula per passare da uno all'altro.
- La foto aerea in WGS84 o Web Mercator va portata nelle coordinate della pista con la trasformazione rigorosa, poi verificata su
  tombini, righe e angoli di case. Qui lo scarto è 0,3–0,5 m.

## Strada

È la parte che conta di più per la guida: va finita prima di tutto il resto.

1. Lisciare l'asse con una spline penalizzata, senza tagliare le curve, e ricampionarlo ogni 0,5 m.
2. Leggere le quote su sezioni trasversali e ricavare altezza al centro e pendenza trasversale.
3. Scartare i punti sbagliati (ponti, alberi, auto) prima di lisciare il profilo.
4. Prendere le larghezze a sinistra e a destra dal catasto, non un valore fisso, e controllarle sulla foto aerea: negli innesti e
   dove la strada è stata rifatta il catasto può essere vecchio.
5. Creare una griglia fitta per le collisioni e una mesh separata per la parte visibile.
6. Fare le righe con una mesh o una striscia di texture a parte dove il disegno cambia (innesti, isole, zebrature), non con la texture
   ripetuta dell'asfalto.

Controllo: con una linea di raggi verso il basso lungo tutta la strada non devono esserci buchi, gradini o normali rovesciate.
Sull'asfalto che le auto percorrono un gradino di 1 cm si sente già.

**Piazzali, posteggi, stradine.** Sono la prima cosa che si vede fuori strada e quella che viene peggio dal modello del terreno: il LiDAR
ha rumore di 5–10 cm, e su un piazzale piano si nota subito. Vanno trattati come la strada: contorno dalla foto aerea, superficie lisciata
con pendenza vera, bordo cucito all'asfalto della cantonale senza gradino.

## Superfici

I nomi delle mesh di collisione iniziano con un numero seguito dalla chiave di `surfaces.ini`: `1ROAD_000`, `1WALL_...`. Superfici usate qui:

| Chiave | Attrito | Uso |
|---|---|---|
| `ROAD` | 0,97 | Asfalto |
| `CIOTTOLI` | 0,93 | Ciottolato, con vibrazione leggera |
| `BANCHINA` | 0,80 | Bordo della strada |
| `GRASS` | 0,60 | Prato |

`1WALL` è una chiave del gioco e non va messa in `surfaces.ini`. Una mesh con `renderable=0` è invisibile ma si urta: conviene tenere le
collisioni separate dalla grafica, più semplici e lisce.

## Terreno

- Usare il modello del terreno con l'ortofoto come colore e texture ripetute per il dettaglio vicino (shader `ksMultilayer`).
- Abbassare il terreno sotto la strada e cucirlo ai bordi, altrimenti spunta dall'asfalto. La cucitura deve usare gli stessi vertici: una
  fessura di 3 cm fra banchina e prato si vede come una riga scura per tutta la strada.
- La foto aerea ha le ombre stampate dentro e, vicino alla strada, auto e alberi visti dall'alto. Vanno tolti: con il sole del gioco si
  vedono due ombre diverse.
- Anche il bosco della foto è quasi nero, perché chi l'ha scattata aveva il sole basso. Sotto gli alberi del gioco restano macchie scure e i pendii lontani diventano a strisce. Qui i pixel
  più scuri prendono il colore medio delle cime illuminate, con circa metà del contrasto; prati, strade e case restano uguali.
- Montagne: servono fino all'orizzonte vero. Con un riquadro di pochi chilometri mancano proprio le cime che rendono riconoscibile il posto.

## Muri, ringhiere, ponti

- Dare a ogni muro uno spessore reale e un fondo sotto il terreno: un muro a una sola faccia sparisce da dietro e lascia buchi alla base.
- Ogni muro visibile vicino alla strada deve avere anche la collisione, ricavata dalla stessa linea.
- Texture grandi (qui almeno 16 × 4 m) e punto di partenza diverso per ogni muro, per evitare ripetizioni. Il rilievo (`txNormal`) fa più
  effetto di una texture più grande.
- Ringhiere e guardrail: guardare che tipo c'è davvero. In Svizzera è comune un cordolo basso di calcestruzzo con montanti, nastro a doppia onda e
  corrimano a tubo; un muretto con sopra una ringhiera sembra simile da lontano ma chiude la vista ed è sbagliato.
- Ponti: il modello del terreno li riempie e il risultato è un muro pieno. Vanno riconosciuti e costruiti a parte: impalcato, spalle, arco o travi,
  torrente che passa sotto.
- **I muri di sostegno non sono verticali.** Quelli di pietra a monte rientrano di circa 20 cm per ogni metro di altezza (5:1), quelli a massi di 25 cm (4:1). Tutti
  a piombo sembrano finti, anche con la texture giusta. Inclinandoli, terreno, piante e collisioni dietro la cima devono arretrare insieme a loro.
- Le file di pietre seguono la strada, non il terreno: se la texture si aggancia alla quota del suolo punto per punto, ai capi dei muri si torce.
- Non mettere un guardrail ovunque ci sia un pendio: su questa strada molti tratti ne sono privi. Dove quelli falsi sono stati tolti resta una barriera invisibile sul ciglio,
  a 4,5–7,5 m dal centro della strada, per non far cadere l'auto fuori dal modello.
- Le estremità di guardrail e muri vanno finite (nastro che scende a terra, testata, ansa del corrimano): i tagli netti si notano molto.

## Vegetazione, sassi

- Fino a 20 m dalla strada: modelli 3D. Da 20 a 200 m: piante in 2D. Oltre: solo terreno.
- La base delle piante in 2D non deve finire con un taglio dritto: su un pendio, dal lato a valle, si vede un rettangolo sospeso. Basta ritoccare la trasparenza della texture:
  bordo irregolare che sale verso le punte dei rami, e solo il tronco fino a terra.
- Le trasparenze si perdono da lontano: in ogni livello ridotto della texture la parte piena deve coprire quanto nel primo, altrimenti gli alberi si svuotano o si riempiono.
- Preparare molte varianti e distribuirle con posizione, altezza e tipo presi dai dati, non a caso.
- Appoggiare ogni pianta e ogni sasso al terreno finito, non al modello del terreno: basta un'altra lisciatura per lasciarli sospesi.
- Un tronco o un masso vicino alla strada ha la sua collisione, e la collisione segue l'oggetto quando lo si sposta o lo si toglie.

## Edifici

1. Forma, falde e altezze dal modello ufficiale.
2. Colore del tetto dall'ortofoto.
3. Tipo e piani dal registro degli edifici.
4. Facciate: le fotografie servono per misurare, non come texture. Trovare la posizione della macchina fotografica sul modello delle case,
   raddrizzare la parete e leggere aperture, colori e materiali.
5. Disegnare la skin da quelle misure: intonaco, pietre, zoccolo, cornici, insegne, crepe e colature. Una foto incollata sul muro resta sfocata
   da vicino e ha ombre, auto e persone stampate dentro.
6. Lati senza foto: intonaco e finestre della stessa casa.

Le aperture delle case fotografate e di quelle entro 4 m dalla strada sono in rilievo. Per ogni facciata c'è una scheda con le aperture in metri
(sinistra, destra, basso, alto), il tipo (finestra, imposta chiusa, inferriata, porta) e i colori. Lo script taglia i buchi nella parete e aggiunge
vetri, telai, davanzali, imposte e porte. Per leggere le misure conviene stampare ogni facciata con sopra una griglia di 1 m.

**Edifici simbolo.** Pochi edifici fanno riconoscere un paese: chiesa, stazione, ostello, distributore, albergo. Il modello ufficiale dà solo una scatola:
questi vanno rifatti a mano. Il metodo che ha funzionato: ricavare la camera di 3–4 fotografie dai punti noti, rifare la stessa inquadratura nel gioco,
metterle una accanto all'altra e correggere finché proporzioni e numero di finestre tornano.

## File del gioco

I `.kn5` sono scritti direttamente (versione 5): intestazione `sc6969`, texture DDS, materiali, albero dei nodi. Regole che hanno evitato problemi:

- Al massimo 65535 vertici per mesh, perché gli indici sono a 16 bit.
- Facce visibili in senso antiorario: il gioco non disegna il retro.
- Texture DXT1 per i materiali opachi e DXT5 per quelli con trasparenza, con tutte le mipmap.
- Mesh divise per tratti di 60–120 m e con distanza massima (`lod_out`) per gli oggetti piccoli: il gioco disegna solo quello che serve.
- Più file `.kn5` divisi per tema, elencati in `models.ini`. Qui ognuno resta sotto 190 MB.
- Vetri con `ksPerPixelReflection`, foglie con `ksPerPixelAT`, muri con rilievo `ksPerPixelNM`, terreno e asfalto con `ksMultilayer`.
- Rilievo: servono mappe in convenzione DirectX e tangenti calcolate dalle UV. Con UV specchiate il rilievo si rovescia.

In alternativa si può esportare un FBX e convertirlo con ksEditor.

**Luce dei materiali.** Il gioco regola da solo l'esposizione: conta il rapporto fra un materiale e l'altro, non il valore assoluto. Nelle foto vere
l'asfalto è molto più scuro del calcestruzzo e dell'intonaco. Qui, dopo una prova con le stesse viste e valori diversi, tutti i materiali sono stati portati a
`ksAmbient` e `ksDiffuse` di circa 0,3 e l'asfalto a circa 0,23. Conviene fare questa prova presto e nel gioco vero: un programma di resa non basta.

## Percorsi e linea AI

Ogni percorso ha:

- `models_<nome>.ini`, cartella `<nome>/` con `ai/`, `data/` e `map.png`, cartella `ui/<nome>/`
- un piccolo `.kn5` con i punti `AC_START_n`, `AC_PIT_n`, `AC_HOTLAP_START_0`, `AC_TIME_n_L/R`, `AC_AB_START_L/R` e `AC_AB_FINISH_L/R`

La linea AI si calcola con la traiettoria di curvatura minima dentro i bordi, poi le velocità con limiti di aderenza, accelerazione e frenata.
Vale la pena scrivere `fast_lane.ai` completa di griglia di ricerca, copiando la struttura da una pista originale.

Il portale di partenza sta circa 9 m dopo la linea, così le prime auto vedono il semaforo. In gara lo comanda `data/semaphore.ini`
(oggetti `AC_SEMAPHORE_RED_n` e `AC_SEMAPHORE_GREEN_1`).


# 3. Farla vivere: Custom Shaders Patch

Il gioco originale sa caricare una pista, ma non sa accendere un lampione né mettere un'auto parcheggiata contro cui sbattere. Tutto questo passa da Custom Shaders Patch
(CSP): la configurazione sta in `extension/ext_config.ini`, gli script Lua accanto.

**Conseguenza da dire a chi scarica:** la pista richiede CSP. Per dare un corpo solido alle auto serve la fisica estesa, che si chiede in `data/surfaces.ini`; il gioco senza CSP
non capisce quella riga e non carica la pista.

```
[SURFACE_0]
WAV_PITCH=extended-0

[_SCRIPTING_PHYSICS]
ALLOW_TRACK_SCRIPTS=1
```

## Regole per gli script

- Ogni script è una sezione `[SCRIPT_...]` di `ext_config.ini`. I dati salvati dal giocatore (`ac.storage`) sono legati alla cartella della pista e al **numero** dello
  script: gli script nuovi vanno sempre in coda, altrimenti si perdono i tempi migliori. Per avere impostazioni comuni a più circuiti: `ac.storageSetPath('nome')`.
- Niente nomi di cartelle o di percorsi scritti nello script: lo stesso file gira in tutti i circuiti e capisce da solo dove si trova dalla posizione delle auto.
- Dati e codice separati: `posteggi_dati.lua` è generato da Python, il resto è scritto a mano.
- Niente oggetti nuovi creati a ogni fotogramma e niente raggi se non servono. Misurare il tempo di ogni script (`os.preciseClock`): qui il limite è circa 1 ms per tutto.
- Provare gli script fuori dal gioco prima di avviarlo (vedi parte 5).

## Auto parcheggiate

- I posti vengono dalla foto aerea e da OpenStreetMap: ognuno ha posizione, direzione, tipo di mezzo e probabilità di essere occupato. Prima di accettarlo si controlla con
  i raggi che le ruote tocchino terra, che non ci siano muri in mezzo e che l'auto resti fuori dalla carreggiata.
- A ogni partenza si sorteggia quali sono occupati: non si sa mai se una piazzola è libera.
- Zone sempre libere: griglie, box, partenza dell'hotlap, spazio di frenata dopo i traguardi.
- Modelli propri e leggeri, senza marchi: otto auto, furgone, autocarro e autopostale. Le 36 più vicine si disegnano insieme.
- Vicino a un'auto vera ognuna ha un corpo solido, spento finché nessuno la tocca: un corpo acceso scivola in discesa anche da fermo.

### Urti contro le auto
La prima versione lasciava fare tutto ai corpi rigidi di CSP: le auto colpite saltavano, giravano come trottole o affondavano nell'asfalto. Misurato nel gioco (CSP 0.2.11, `urti.lua` nasce da qui):

- CSP si accorge del contatto circa 0,1 s in ritardo, con le carrozzerie già dentro l'una nell'altra per più di un metro. Le separa verso l'alto, con rotazioni fino a 23 rad/s.
- Un corpo semi-dinamico che ha già seguito una posa non torna libero a comando: 17 sequenze di comandi provate, nessuna affidabile. Un corpo creato libero (`physics.RigidBody(forma, kg, baricentro, false, false)`)
  si guida con `setTransformation` e `setVelocity`, si ferma e si risveglia con `setEnabled` e si riusa con `setInWorld`. `isEnabled()` risponde con un fotogramma di ritardo.
- `dispose()` su un corpo in movimento fa chiudere il gioco: meglio spegnerlo, toglierlo dal mondo e tenerlo per la volta dopo.
- `physics.addForce` su un'auto dura un solo passo di fisica (3 ms): per dare un impulso J serve la forza J / 0,003.

Quindi l'urto si calcola prima che avvenga: due rettangoli in movimento, momento del contatto, impulso con rimbalzo 0,10–0,30 e attrito 0,35. L'auto colpita prende velocità e rotazione, poi quattro ruote finte
(molla, smorzatore, aderenza 0,85) la fermano; quella del giocatore prende la spinta contraria. Provato fuori dal gioco da 20 a 144 fotogrammi al secondo con lo stesso esito.

Resta un effetto da correggere a parte: dopo il contatto CSP continua a separare le carrozzerie verso l'alto, e un'auto alta può finire in piedi sul paraurti. Limitare la velocità di rotazione non basta, bisogna
limitare l'angolo: oltre 5° di beccheggio o 9° di rollio rispetto al suolo la rotazione si inverte, e l'auto non può risultare ferma finché non è di nuovo sulle ruote.

Misure nel gioco, KTM X-Bow contro auto in movimento (prove fatte con il traffico; il calcolo per le auto posteggiate è lo stesso):

| Urto | Giocatore, prima e dopo | Altra auto, prima e dopo |
|---|---|---|
| Tamponamento | 90 → 76 km/h | 68 → 76 km/h |
| Tamponamento forte | 110 → 71 km/h | 50 → 72 km/h |
| Frontale | 45 → 1 km/h | 19 → 7 km/h all'indietro |
| Frontale forte | 80 → 12 km/h | 25 → 22 km/h all'indietro |
| Tamponamento di spigolo | 77 → 53 km/h | 43 → 53 km/h |

Per misurare un urto nel gioco: inseguire il bersaglio su un rettilineo, lasciare libera l'auto mezzo metro prima del contatto (chi continua a imporre la velocità spinge un'auto dentro l'altra) e non scattare
fotografie durante l'urto, perché ogni schermata ferma gli script per qualche decimo mentre la fisica va avanti.

## Traffico: provato e lasciato fuori

La versione 1.1.0 non ha traffico. Uno script completo è stato scritto e funzionava: da 0 a 10 veicoli per chilometro nei due sensi, autobus alle fermate, sorpassi, fari. È stato tolto prima di pubblicare
perché ogni difetto sistemato ne faceva vedere un altro (urti, luci, modelli, avversari guidati dal gioco) e la pista non era mai finita. Chi vuole riprovarci lo trova in `strumenti/fase3.zip`,
cartella `lavoro3/traffico`. Consiglio: pubblicare prima la pista, il traffico dopo e a parte. Com'era fatto:


- La strada è una fila di punti ogni 4 m con corsie, quota, limite, larghezza e distanza di visibilità. Un veicolo è solo un numero lungo la strada più uno spostamento laterale.
- Ogni guidatore ha un carattere: quanto rispetta il limite, quanta accelerazione laterale accetta in curva, che distanza tiene, quanto è pronto a farsi da parte.
  La distanza da chi precede segue un modello noto (IDM, Intelligent Driver Model): basta quello per avere code, frenate e ripartenze credibili.
- Il calcolo va a passi fissi di 0,1 s con numeri a caso propri, così lo stesso seme dà lo stesso traffico anche in rete.
- Le auto compaiono e spariscono solo dove la telecamera non può vederle: dietro una curva, non a una distanza fissa.
- Le auto del traffico sono quelle stradali del gioco, prese dall'installazione di chi gioca. I mezzi che il gioco non ha (autopostale, camion, furgone, trattore) e le auto
  generiche dei posteggi sono stati costruiti apposta, senza marchi.

### Altri modi per avere traffico
| Metodo | Che cosa serve | Limiti |
|---|---|---|
| Script della pista (quello provato qui) | `traffico_dati.lua` generato dalla strada | Auto semplificate: niente danni visibili, fisica vera solo dopo l'urto |
| *AI flood*, in CSP > New AI behaviour | Modalità Track Day con avversari, pista di almeno 7 km (il minimo si cambia), `ai/fast_lane.ai` | Auto vere con fisica e danni, ma tutte nel verso della linea AI. Per i due sensi serve una linea ad anello, che sale in una corsia e scende nell'altra. Pesa molto sul processore |
| Modalità *Traffic* di CSP | Etichetta `traffic-planner-ready` nel percorso, `data/traffic.json` fatto con `csp-traffic-tool`, pacchetto di auto a parte | Sperimentale; stessi corpi rigidi, quindi stessi difetti negli urti |
| AssettoServer | Server proprio, linee AI per corsia, `EnableAi` | Solo in rete |

Guide: [linee AI per il traffico nei due sensi](https://www.overtake.gg/threads/tutorial-on-making-2-way-traffic-or-other-ai-lines-and-layouts.207221/), [traffico fuori linea](https://www.patreon.com/Proakd/posts/offline-traffic-97622978),
[incroci in AssettoServer](https://github.com/compujuckel/assettoserver-docs/blob/master/versioned_docs/version-0.0.50/ai-splines/junctions_guide.md).

### Usare le auto del gioco nella pista

Uno script della pista può leggere **solo la propria cartella** `extension/`: `loadKN5` e `io.fileExists` su `content/cars/...` rispondono sempre «File is missing». La
configurazione invece può. La strada che funziona:

1. un piccolo modello della pista, `mezzi.kn5`, con un nodo vuoto per ogni auto (`AUTO_01`, `AUTO_02`...);
2. in `ext_config.ini` una sezione per auto, che ci mette dentro il modello originale:

```
[MODEL_REPLACEMENT_90]
ACTIVE = 1
FILE = mezzi.kn5
INSERT = ../../../cars/abarth500/abarth500.kn5
INSERT_IN = AUTO_01
```

3. lo script muove il nodo con `setPosition` e `setOrientation`.

Tre cose imparate provando:

- Il nodo deve avere una matrice ruotata, anche di poco. Con la matrice identità CSP considera ferme le mesh, le raggruppa e le scarta quando il nodo si sposta: l'auto gira senza
  tetto e senza parafanghi.
- Se l'auto non è installata, il nodo resta vuoto e il gioco parte lo stesso. Con `models.ini`, che pure accetta quel percorso, un file che manca può fermare il caricamento.
- Si carica solo il modello principale, con circa 40 MB di texture e 180 mesh, e ogni sezione dà una sola auto. Lo script nasconde abitacolo, vetri rotti e pezzi piccoli. Per averne
  tante insieme, come nei posteggi, servono modelli propri e leggeri.
- Alcune auto hanno una livrea da gara nella texture della carrozzeria: per il traffico si sostituisce con una tinta unita, dallo script, senza toccare i file del gioco.

## Oggetti che si rompono

I paracarri sono nodi separati (`PARA_001`...) con dentro il paletto intero e i pezzi già spaccati. Lo script guarda la distanza fra la sagoma dell'auto e il paletto, nasconde
l'intero e fa volare i pezzi con la velocità dell'urto. L'auto non sente quasi niente: così un errore di mezzo metro non rovina la gara.

## Lampioni

- Prima il rilievo: nella foto aerea a 10 cm un lampione si riconosce dalla testa chiara e dall'ombra lunga del palo, e dalla lunghezza dell'ombra si ricava l'altezza. Qui i
  lampioni messi a caso erano 50, quelli veri 104, quasi nessuno nello stesso punto.
- Il vetro di ogni testa è una mesh con un materiale proprio (`lamp_vetro_...`). In `ext_config.ini` una sezione `[LIGHT_SERIES_...]` mette una luce in ogni gruppo di quei vetri e una
  `[MATERIAL_ADJUSTMENT_...]` accende il vetro: le posizioni non sono scritte da nessuna parte e la luce segue il palo se lo si sposta.
- L'accensione dipende dall'altezza del sole (`[CONDITION_0]`, `INPUT=SUN`), con dissolvenza.
- Le ombre dei lampioni restano spente: sono la voce più cara. Contano quante luci sono accese **insieme** (qui al massimo 15), non quante sono in tutto.

## Erba 3D

`[GRASS_FX]` fa crescere l'erba sui materiali indicati (`GRASS_MATERIALS`) e la ferma su quelli elencati in `OCCLUDING_MATERIALS`. Ogni materiale nuovo di strada, piazzale o muro va
aggiunto alla seconda lista, altrimenti l'erba cresce dall'asfalto.

## Semaforo e settori

- In gara il semaforo è quello del gioco. In Hotlap e Practice lo accende `partenza.lua` quando l'auto è ferma prima della linea.
- Il gioco non mostra i tempi intermedi sulle piste da A a B: uno script (`cronografo.lua`, prima `settori.lua`) li calcola dalle porte dei settori e li confronta con i tempi migliori. Il pannello sullo schermo mostra settore, totale e una casella per settore; per il totale salva anche i tempi del giro migliore a ogni linea.


# 4. Correggere una pista finita

Rigenerare tutta la pista per ogni correzione è lento e rimette in discussione quello che già va bene. Dalla versione 1.0.0 le correzioni si fanno
sui `.kn5` finiti, con piccoli moduli Python (`strumenti/pulizia.zip` e `strumenti/fase3.zip`):

- `kn5.py` legge e scrive i `.kn5` senza perdite: un file letto e riscritto è identico byte per byte.
- `pista.py` tiene la pista in memoria. Regola fissa: non si cancellano e non si riordinano i vertici; si cambiano valori, si tolgono triangoli, si aggiunge
  in coda. Così più moduli possono lavorare sulla stessa mesh senza disturbarsi.
- Ogni modulo è un file `correzioni.py` con una funzione `correggi(P)`, si occupa di una cosa sola e scrive nel resoconto quanti casi ha trovato.
- I moduli girano in ordine: prima strada e piazzali, poi terreno, muri, case, texture, oggetti e piante, per ultima la luce. Chi viene dopo misura la
  geometria com'è in quel momento: mai indici o quote scritti a mano.
- Gli originali non si toccano: si parte sempre dalla versione pubblicata e si scrive in un'altra cartella. Un modulo sbagliato si butta e si rifà.

Chi sposta un oggetto sposta anche la sua collisione. Dopo ogni modulo un confronto automatico dice quali collisioni sono cambiate e quali no.

# 5. Controllare

## Immagini calcolate

Un piccolo server (`server.py`) carica la pista una volta sulla scheda grafica e poi risponde in un secondo: vista del guidatore a un certo metro,
vista dall'alto, solo collisioni, solo rilievo, facce rovesciate in magenta, triangolo sotto un punto dell'immagine. Con questo si guarda tutta la strada nei due versi
in pochi minuti. Tre modi di guardare che trovano quasi tutto:

1. **Accanto alla foto aerea** (`aerea.py`): stessa identica vista, vero a sinistra e gioco a destra. È il modo migliore per trovare quello che manca, che è di troppo o che è spostato.
2. **Dalla stessa posizione di una fotografia**: si ricava la camera e si confronta.
3. **Prima e dopo**: ogni correzione si guarda anche in quattro punti a caso dove non doveva cambiare niente.

## Misure

- Raggi verso il basso ogni pochi centimetri: buchi, gradini, oggetti sospesi o sepolti.
- Raggi dall'occhio del guidatore verso il bordo della strada: fessure da cui si vede il cielo.
- Oggetti visibili senza collisione e collisioni senza oggetto visibile, entro 6 m dalla strada.
- Bordi delle carte di foglie: dove la parte piena tocca il bordo, la chioma è tagliata. Le foglie hanno due facce: prima di cercare i bordi liberi vanno tolte le facce doppie.
- Piante e paracarri contro l'asse vero della strada, non contro la linea AI, che si sposta di qualche metro.
- Triangoli e mesh nelle 100 viste di riferimento, per sapere quanto pesa ogni aggiunta.

## Prove nel gioco

Le immagini calcolate non bastano: luce, erba 3D, script e fisica si vedono solo nel gioco. Una prova automatica (`prova.py`):

1. copia la pista in `content/tracks` con un nome nuovo, eventualmente con pochi modelli per usare meno memoria;
2. salva `race.ini` e tutti i file dell'utente, scrive la prova e avvia `acs.exe` direttamente;
3. una piccola applicazione Lua sposta la telecamera lungo la strada, scatta le foto, segna i fotogrammi al secondo e chiude il gioco;
4. rimette i file com'erano e toglie la cartella di prova.

Da sapere:

- Il gioco all'uscita riscrive alcuni file (`cfg/video.ini`, `out/race_out.json`, tempi migliori): vanno salvati prima e rimessi dopo.
- La telecamera libera di Custom Shaders Patch taglia tutto quello che sta entro circa 5 m: l'asfalto davanti alla telecamera sparisce, ma la pista non ha
  difetti. Si corregge con `ac.overrideCameraClipPlanes(0.1, 20000)`.
- Le funzioni per la telecamera e per le schermate ci sono nelle applicazioni Lua, non negli script della pista.
- **Far fare tutta la strada al pilota automatico**, con una telecamera che cambia da sola e una foto ogni 20 secondi: in un quarto d'ora trova urti contro cose invisibili, punti stretti e difetti che
  le viste scelte a mano non mostrano. La linea AI da corsa taglia le curve: per questa prova se ne usa una copia che resta nella propria corsia.
- Le prove con gli script vanno ripetute a gioco chiuso prima di aprirlo: un errore nello script di prova fa perdere una sessione intera.
- Provare con cielo sereno, coperto e di notte: un colore giusto col sole può sembrare slavato con le nuvole.
- Confrontare con una pista originale di salita (Trento – Bondone) nelle stesse condizioni: dice subito se luce e contrasto sono plausibili.

Gli script Lua si provano anche fuori dal gioco, con un interprete e una finta libreria che carica le dichiarazioni vere di Custom Shaders Patch: una funzione che non
esiste salta fuori subito, senza avviare niente.


# 6. Pubblicare

## Più circuiti con gli stessi modelli

Nel menu del gioco i percorsi di una pista stanno tutti sotto lo stesso nome. Qui sono diventati cinque circuiti separati, ognuno con Uphill e Downhill:

| Cartella | Contenuto |
|---|---|
| `rossa_hinterrhein` | Uphill, Downhill e tutti i modelli grandi |
| `grono_rossa`, `grono_passo_san_bernardino`, `mesocco_hinterrhein`, `san_bernardino_hinterrhein` | Uphill, Downhill, con fisica, linee e partenze proprie |

I modelli pesano circa 3 GB e stanno una volta sola: nei `models*.ini` degli altri quattro circuiti il percorso è relativo, per esempio
`FILE=../rossa_hinterrhein/strada.kn5`. Il gioco lo accetta (provato in salita e in discesa). Conseguenza: le cinque cartelle vanno installate insieme.
La divisione è fatta da uno script alla fine del lavoro, così durante le correzioni si ha una pista sola.

Nomi, descrizioni e messaggi nel gioco sono in inglese, perché chi scarica la pista arriva da tutto il mondo. I cartelli stradali restano quelli veri, in italiano.

## Una strada più lunga: Rossa – Hinterrhein

La seconda pista (66 km, script in `strumenti/rossa.zip`) usa lo stesso metodo. Quello che cambia con la lunghezza:

- **Vista dalla strada.** Per ogni pezzo di terreno si calcola se e da quanto lontano si vede dalla strada: maglia fitta e foto a 10 cm vicino, maglia larga lontano. Senza questo passaggio 66 km non stanno in memoria.
- **Percorsi corti dagli stessi modelli.** Le quattro piste corte hanno solo fisica, linee e partenze proprie; tutto il resto lo leggono dalla cartella della strada intera.
- **Settori.** Il gioco mostra le sue notifiche solo per i primi tre. Con settori da 5 km servono tabelloni e tempi scritti in Lua.
- **Fessure fra i triangoli della strada.** Se un raggio verticale vicino alla linea delle auto non trova asfalto, il gioco si blocca al caricamento. Una rete invisibile 6 cm sotto la strada lo evita (`rete.py`), e `assembla/sotto.py` controlla tutta la linea.
- **Parti lontane.** Un oggetto con `lod_in` maggiore di 0 e `lod_out` uguale a 0 resta sempre disegnato: si vedono alberi doppi. Dare sempre un `lod_out`.
- **Strade dritte.** I bordi misurati dalle foto aeree ondeggiano di qualche decimetro e guidando si vede. Non si usano così come sono: dall'asse si ricavano rettilinei, archi e raccordi, poi larghezze e quote lisce (cartella `righello/`). Qualche centimetro di differenza dalla realtà non si nota, un'onda sì.
- **Misurare sempre sull'originale.** Se una quota si misura sulla strada già corretta dal giro prima, le onde restano e nascono gradini dove finisce la correzione.
- **Foto e file.** Gli script di una pista non possono salvare file, e il gioco non dà errore. Serve un'app Lua a parte (`app/sb90_photos`), che riceve i segnali dalla pista.
- **Finestre accese.** I vetri si trovano dal colore della texture delle facciate; davanti a ognuno va un pannello luminoso con l'immagine di una stanza, raggruppato per orario. Lo script accende e spegne i gruppi interi (12 in tutto) e sposta sette luci vere sui punti più vicini: di più costa fps e non si nota (cartella `finestre/`).
- **Catarifrangenti e righe.** `extBounceBack` rimanda la luce dei fari verso chi guida, ma sui materiali `ksMultilayer` dell'asfalto non fa niente. Per le righe serve uno strato sottile a parte, `ksPerPixel`, visibile solo di notte.
- **Righe della strada.** Si disegnano dalla mezzeria vera, cioè la media dei due bordi, non dall'asse usato per costruire la strada. Dove la foto non basta: dritte fino alla riga dopo, archi di cerchio con un raggio credibile, oppure una curva dolce fino al prossimo punto conosciuto.
- **Foto aerea con un cantiere.** Le foto di swisstopo degli anni prima mostrano lo stesso posto senza lavori: controllare sempre l'anno e, se serve, tornare indietro.
- **Asfalto intoccabile.** Quando la guida va bene, ogni correzione di grafica si chiude con `prove/asfalto_uguale.py`: confronta quasi un milione di punti della carreggiata con la versione prima.
- **Cartelli e lampioni si guardano guidando.** Vanno provati nei due sensi e dall'altezza degli occhi: dall'alto non si vede che un cartello ne copre un altro.
- **Mappa del gioco.** `map.png` viene disegnata a grandezza fissa: più è fine l'immagine (qui 4 m per punto), meno strada si vede e più è leggibile.
- **Pubblicazione.** I modelli (circa 3 GB) superano lo spazio gratuito di Git LFS: nel repo stanno solo gli script, la pista si scarica dalla Release.

## Controlli prima di pubblicare

- Strada senza buchi né ostacoli su tutta la lunghezza
- Punti di partenza circa 1 m sopra la strada, orientati nel verso di marcia
- Linea AI che non attraversa muri
- Spazio attorno alle auto in griglia (qui almeno 2,2 m)
- Tutti i modelli elencati nei `models*.ini` presenti, numerati senza salti e nessun modello dimenticato
- Stesse collisioni di prima, tranne quelle corrette apposta
- Nessun doppio strato fisico nella stessa maglia, nessun gradino su tutta la larghezza della strada
- Nessun modello che copre l'asfalto, nessun nodo di paracarro sulla carreggiata
- Nessun numero non valido nei modelli
- Giro completo nel gioco, in salita e in discesa, di giorno e di notte, con i posteggi pieni e vuoti

## GitHub

1. Copiare `strumenti/`, `.github/`, `.gitattributes` e `.gitignore`.
2. Cambiare i nomi delle cartelle in `strumenti/crea_zip_rossa.py` e in `.github/workflows/release.yml`.
3. Tenere la pista fuori dal repo, in una cartella con le istruzioni per chi scarica.
4. Creare lo zip con `python strumenti/crea_zip_rossa.py CARTELLA --pezzi DIR`: lo controlla e lo divide in pezzi sotto i 100 MB.
5. Inviare i pezzi sul ramo temporaneo `consegna/v...`, che ha solo quei file e nessuna storia in comune con `main`.
6. Aggiornare `CHANGELOG.md`, fare commit e push, poi creare il tag `v*`: GitHub rimette insieme i pezzi, pubblica lo zip e toglie il ramo. Un file allegato a una Release deve stare sotto 2 GB.

## Licenze

- Le texture delle facciate (`paesi.kn5`) sono CC BY-SA 4.0: chi le riusa deve citare la fonte e gli autori delle foto di riferimento elencati nel
  [README](README.md), e mantenere la stessa licenza.
- I dati geografici richiedono la citazione della fonte: vedi il README.
- Le texture e i modelli di Poly Haven sono CC0: si possono ridistribuire dentro la pista, citarli è una cortesia.
- Per il resto della pista il repo non contiene una licenza: chiedere all'autore prima di riusarne i file.
- La figura alla partenza deriva dal corpo base di MakeHuman, con licenza CC0.
- Marchi e loghi vanno tolti da facciate, distributori e cartelli.
- Le auto del gioco e delle mod non si ridistribuiscono: i posteggi usano modelli costruiti apposta.

# 7. Consigli ed errori da non ripetere

## Ordine di lavoro consigliato

[STANDARD.md](STANDARD.md) raccoglie le regole comuni a tutte le tratte (cartelli, righe, barriere, case, gallerie, controlli): chi comincia una strada nuova parte da lì.

1. Strada con collisioni, terreno grezzo e linea AI: provarla nel gioco.
2. Piazzali, posteggi e stradine, lisci come la strada.
3. Muri, ringhiere, guardrail e ponti, con la loro collisione.
4. Superfici, asfalti e righe.
5. Vegetazione e sassi.
6. Case con forma e tetti veri, poi facciate e luoghi riconoscibili.
7. Montagne fino all'orizzonte e luce dei materiali.
8. Script: tempi, lampioni, auto parcheggiate, oggetti che si rompono.

Conviene partire con un tratto di 1–2 km fino al punto 4, provarlo nel gioco, poi estendere alla strada intera.

## Consigli

- **Andare sul posto.** Un'ora di video dal cruscotto, nei due versi, e qualche foto dei punti particolari valgono più di qualsiasi dato. Chi conosce la strada trova in un
  minuto errori che nessun controllo automatico vede: un muro che non esiste, un ponte sbagliato, un cartello che manca.
- **Segnare i difetti con metro e lato**, con una schermata. «Al km 3,9 a destra» si corregge subito, «quel muro strano» no.
- **Guardare il vero prima di disegnare.** Ogni volta che qualcosa è stato inventato, poi è stato rifatto.
- **Poche cose fatte bene.** Da guidatore si vedono la strada, i primi 10 m ai lati, l'orizzonte e gli edifici simbolo. Il resto può essere semplice.
- **Curare i dettagli che si ripetono.** Interno dei tornanti in lastre di pietra, paracarri tondi, pilastrini con la stanga di legno, segni di gomme, tetti di piode, gerani ai
  balconi: fatti bene una volta tornano in tutta la pista e danno il carattere del posto.
- **Tenere d'occhio il peso da subito.** Conta quello che si vede insieme, non il totale. Dare a ogni aggiunta un tetto di triangoli e di memoria.
- **Un difetto trovato una volta diventa un controllo automatico.** Così non torna.

## Errori da non ripetere

Quasi tutti sono errori fatti davvero su questa strada, gli altri sono stati visti appena in tempo. Per ognuno: come non rifarlo e, se è già successo, come rimediare. Dove è indicato uno script, sta in `strumenti/rossa.zip`.

### Strada e fisica

| Problema | Causa | Come evitarlo | Come risolverlo |
|---|---|---|---|
| L'auto saltella su un asfalto che sembra liscio | Asfalto e rete di sicurezza, 6 cm più sotto, nella stessa maglia fisica: il gioco sceglie a caso fra i due strati, con colpi fino a 1,5 g | Una maglia per ogni strato, mai due sovrapposti insieme | `prove/stesso_pezzo.py` trova i tratti; `assembla/monta.py` divide le maglie per file di provenienza. Poi misurare i colpi nel gioco: devono restare sotto 0,2 g |
| Rettilinei che ondeggiano, righe e cordoli storti | Bordi misurati dalla foto aerea usati così come sono | Dall'asse ricavare rettilinei, archi e raccordi, poi larghezze costanti | Rifare il tratto con `righello/`. Correggere i singoli punti non basta: l'onda si sposta soltanto |
| Le onde restano anche dopo la correzione, e in fondo c'è un gradino | Quote misurate sulla strada già corretta dal giro prima | Tenere una base che nessuno modifica e misurare solo lì | Ripartire dalla base; `prove/piano_tot.py` segnala i salti nuovi |
| Il gioco si blocca al caricamento | Accanto alla linea AI un raggio verso il basso cade in una fessura fra due triangoli | Rete invisibile 6 cm sotto tutta la carreggiata (`rete.py`), in una maglia sua | `assembla/sotto.py` elenca i punti: devono essere 0 |
| Buchi e gradini appena fuori dalla linea ideale | I controlli guardavano solo 0,8 m a destra e a sinistra della linea | Controllare tutta la larghezza, soprattutto dove un pezzo rifatto tocca quello vecchio | `prove/gradini_tutti.py` li trova, `cuciture/fai.py` li chiude |
| Una ruota resta incastrata lungo i muri | Strisce di riempimento con la quota relativa alla strada usata come assoluta: erano centinaia di metri più in alto. Era stato controllato solo il numero dei pezzi | Scrivere accanto a ogni quota se è relativa o assoluta | Rileggere le quote nel file finale (`prove/linee_cordoli.py`) e rifare il riempimento |
| Gradino fra asfalto e prato quando si taglia una curva | Terreno abbassato sotto la strada e mai riportato su al bordo | Terreno alla stessa quota del bordo, abbassato solo sotto l'asfalto | `livello/`, controllo con `livello/gradino.py` |
| Scalino all'ingresso di un piazzale | Quota del piazzale presa dal prato accanto | Prendere le quote solo da punti sull'asfalto | Rilisciare il piazzale con la pendenza vera, poi ricucirlo alla strada |
| Piazzali ondulati | Rumore del modello del terreno | Trattarli come la strada | Lisciarli con la pendenza vera |
| Si passa attraverso muri e scale | Oggetto visibile senza collisione | Creare la collisione dalla stessa linea dell'oggetto | Raggi orizzontali entro 6 m dalla strada: elencano gli oggetti senza collisione |
| Ci si ferma contro qualcosa che non si vede, o un paracarro vola via in mezzo alla strada | Spostata solo la forma visibile: collisione o nodo sono rimasti dov'erano | Forma, collisione e nodo si muovono sempre insieme | `voli_dove.py` elenca i nodi sulla carreggiata |
| Asfalto coperto da un pezzo di prato o di montagna | Modelli vecchi rimasti sopra il tracciato nuovo | Dopo un cambio di larghezza o di tracciato rifare tutta la catena, non solo la strada | `assembla/copertura.py` (raggi dall'alto), poi `assembla/taglia_montagne.py` |
| Un cartello o una balla sulla corsia nei tornanti | Oggetti messi a distanza fissa dall'asse | Misurare dal bordo vero; se non c'è posto, lasciare via l'oggetto | Cercare tutto quello che sta dentro la carreggiata e toglierlo |
| Righe storte e a pezzi vicino alle isole e nei tratti rifatti | Misurate dall'asse, che vicino agli slarghi si sposta di un metro, oppure posate prima di raddrizzare la strada | Misurare dalla mezzeria vera: la media dei due bordi | `piega/righe_vecchie.py` sposta solo il disegno della texture, `piega/righe_posate.py` e `piega/isole_linee.py` ridisegnano i segni; superficie e fisica restano uguali |

### Terreno, muri e ponti

| Problema | Causa | Come evitarlo | Come risolverlo |
|---|---|---|---|
| Buchi alla base dei muri | Muro appoggiato al terreno | Farlo scendere sotto il terreno | Allungare il fondo dei muri esistenti |
| Buchi nei muri, visibili solo da certi punti | Pezzi tagliati e mai richiusi, muri a una faccia | Ogni muro è un volume chiuso | `buchi/chiudi.py` cerca i bordi liberi e li chiude |
| Riga scura fra asfalto e prato | Strisce non cucite sugli stessi vertici | Condividere i vertici del bordo | Unire i vertici e copiarne le normali |
| Il ponte è un muro pieno | Il modello del terreno riempie i ponti | Fare prima l'elenco dei ponti | Costruirli a parte e togliere il terreno sotto |
| Muri che sembrano di cartone | Tutti verticali | Inclinarli come quelli veri, 5:1 o 4:1 | Arretrare la cima, e con lei terreno, piante e collisione |
| Ringhiera con un muretto sotto, guardrail che nella realtà non esistono | Tipo di bordo scelto da una regola: 18 tratti falsi, 1,7 km | Decidere tratto per tratto con foto e ombre | Togliere quelli falsi e mettere i paracarri, con una barriera invisibile sul ciglio |
| Ciottolato nei punti sbagliati | Posato a zone indicative | Ricavarlo dalla foto aerea | Ridisegnare il contorno sulla foto |
| Doppie ombre e macchie nere sul terreno | Ombre stampate nella foto aerea | Toglierle prima di usare la foto | Portare i pixel più scuri al colore delle zone illuminate |
| Tubo del corrimano sospeso senza montanti | Tubo e montanti costruiti da due funzioni, una mai chiamata | Un controllo che ogni tubo abbia un montante | `prove/corrimano.py` |
| Staccionata o guardrail sospesi oltre il ciglio | Pali appoggiati al bordo della strada, non al terreno sotto di loro | Ogni palo prende la quota del suo punto | `prove/pali_volanti.py`; molti avvisi sono falsi, guardare la foto |
| Due guardrail uno davanti all'altro | Quello nuovo aggiunto senza togliere il vecchio | Dopo ogni barriera nuova cercare quelle vicine e parallele | `prove/doppi_guardrail.py` |

### Case, piante e peso

| Problema | Causa | Come evitarlo | Come risolverlo |
|---|---|---|---|
| La versione nuova è più brutta di quella vecchia | Dettagli tolti guardando solo i numeri | Alleggerire solo dove si va forte. Nei paesi e nei tornanti si va piano e si vede tutto | Stesse viste nel gioco, versione vecchia e nuova accanto, prima di consegnare |
| Case col muro bucato o senza finestre sul retro | Tolte dall'alleggerimento automatico | Non togliere facce dalle case: si vedono da più lati | `case/unisci_muri.py`, oppure riprendere la casa dall'originale |
| Alberi lontani doppi, cespugli sospesi | `lod_in` maggiore di 0 con `lod_out` a 0: la parte lontana resta sempre disegnata | Dare sempre un `lod_out` | `assembla/lod_fine.py CARTELLA` |
| Fps bassi fra gli alberi | Foglie con trasparenza a due passi dalla strada, non il numero di triangoli | Misurare gli fps lungo tutta la strada prima di togliere qualcosa | Semplificare la seconda fila di alberi. Accorciare le distanze di visibilità da solo non basta |
| Cespugli sulla corsia | Controllato il punto di appoggio, non la chioma | Tenere conto del raggio della pianta | Spostare o togliere quelli che superano il bordo |
| Pini tagliati dritti in basso | Carta piatta con le chiome fino al bordo della texture | Lasciare un margine trasparente | Bordo irregolare nella trasparenza, solo il tronco fino a terra |
| Muri e case tutti uguali | Poche texture piccole | Texture grandi, rilievo, una scheda per edificio | Cambiare il punto di partenza della texture per ogni muro |
| Facciate sfocate da vicino | Foto usata come texture | Usare la foto solo per misurare | Ridisegnare la facciata con quelle misure |
| Un luogo «come nella foto» che non lo è | Riconosciuto dalla sola foto aerea, o mai confrontato dalla stessa inquadratura | Rifare l'inquadratura della foto prima di dire che è uguale | Confrontare distanze, numero e oggetti attorno, poi correggere o togliere |
| Pezzi che spariscono o lampeggiano | Coordinate o normali non valide (NaN, normali a zero) nel modello | Controllare ogni file prima di montarlo | `nonnumeri.py` dice file e maglia |
| Segni di gomme e toppe sepolti o sospesi | Posati prima dell'ultima lisciatura | Metterli per ultimi | Riappoggiarli alla superficie finita |
| Lampioni, panchine e cartelli in mezzo a golfi e marciapiedi | Marciapiedi e golfi aggiunti dopo gli arredi | Rimettere a posto gli arredi alla fine della catena | `arredo/via_dalla_strada.py`, `arredo/paracarri_via.py` |
| Fili d'erba 3D che spuntano dall'asfalto | L'asfalto aggiunto dopo ha materiali nuovi, che non sono fra le superfici che fermano l'erba | Ogni materiale nuovo a terra va in `OCCLUDING_MATERIALS` | `assembla/estensione.py`, poi una foto nel gioco: nel visore l'erba non si vede |
| Asfalto nero contro le case nel centro storico | Regola «asfalto fino al muro» usata in tutti i paesi | Scegliere il fondo paese per paese dalle foto | Zona a parte in `piega/fondi.py` |
| Molti cartelli stradali non esistono sulla strada vera (337 facce tolte, 149 cartelli rimessi) | Posati con una regola: «prima di ogni curva», «a ogni discesa» | Un cartello ufficiale solo dove c'è davvero: limiti e confini da OpenStreetMap, poi uno sguardo alla strada | `segnali/metti.py` toglie i vecchi, `segnali/fai.py` mette quelli veri; regole in [STANDARD.md](STANDARD.md) |
| Cartello nascosto dietro un lampione | Il controllo della vista guardava solo ostacoli larghi | Provare la linea di vista da 50, 40 e 25 m, con i pali sottili compresi | `segnali/fai.py`, voce «coperti» nel resoconto |
| Cartello nuovo che si attraversa con l'auto | Tolti i corpi solidi dei pali vecchi, mai creati i nuovi | Ogni palo scrive anche la sua collisione | `fisica_segnali.pkl`, montata da `assembla/monta.py` |
| Cartelli di curva al contrario, nascosti o visti tardi | Messi per una sola direzione e mai guardati da chi guida | Provare la vista da chi arriva, nei due sensi | `prove/frecce_coperte.py` |

### Luce, colori e notte

| Problema | Causa | Come evitarlo | Come risolverlo |
|---|---|---|---|
| Asfalto chiaro come il cemento, pietre bianche accecanti | Stessi valori di luce per tutti i materiali | Tarare i materiali nel gioco, con le stesse viste | Mettere un tetto alla chiarezza: texture × (`ksAmbient` + `ksDiffuse`) |
| Cartelli azzurri o quasi bianchi al sole | Toni scelti nel visore, che non ha la stessa esposizione del gioco | Una foto nel gioco al sole prima di dire che un colore è giusto | Facce a 0,30 / 0,14 / 0,03 in `segnali/fai.py`; più valori si confrontano in una sola prova con `setMaterialProperty` |
| Striscia di tetto che prosegue nel vuoto oltre lo spigolo | Difetto nei dati swissBUILDINGS3D: 395 case su 3607, dalla strada quasi non si nota | Cercare nella pianta del tetto le strisce larghe meno di 60 cm che se ne allontanano più di 70 cm | **Ancora da fare**: km 18,51 (Grono) e km 36,39 (Mesocco, anche un buco nel tetto). Il rimedio esiste nel repo `Julier-`: `lingue()` in `strumenti/case_fai.py` |
| Verde chiaro e giallastro | Foglie ed erba con la stessa luce dell'asfalto | Misurare foto e schermata | Qui foglie × 0,65 e prati × 0,82 |
| Passaggi finti tra asfalti | Sfumatura ovunque | Guardare dove il taglio c'è davvero | Taglio netto tra vecchio e nuovo, sfumatura solo dove c'è |
| In galleria sembra giorno | La luce del cielo entra anche dove c'è il tetto | Prevedere il buio insieme alla galleria | Ombra per vertice in `models.vao-patch` (`galleria/ombra_auto.py`), da rifare dopo l'ultima modifica dei `.kn5`; poi le lampade |
| Le righe non riflettono i fari, qualunque valore si metta | `extBounceBack` non ha effetto sui materiali `ksMultilayer` | Provare un effetto su un pezzo piccolo prima di farlo su tutta la strada | Strato sottile a parte con `ksPerPixel`, visibile solo di notte |
| Di notte gli fps calano nei paesi | Troppe luci vere e troppi gruppi: 14 luci e 21 gruppi costavano da 1 a 6 ms per immagine | Pannelli luminosi per le finestre, luci vere solo per le più vicine | 7 luci e 12 gruppi: circa 1 ms |
| Finestre accese dove non ce ne sono | Vetri cercati solo dal colore della texture | Mettere una misura minima e guardare un foglio con tutti i ritagli | Scartare quelle troppo piccole e rifare l'elenco |
| Un oggetto tutto magenta | Texture che manca nel file | Contare le texture usate e quelle presenti | Aggiungerla o correggere il nome nel materiale |

### Script, tempi e auto del computer

| Problema | Causa | Come evitarlo | Come risolverlo |
|---|---|---|---|
| Tempi migliori spariti dopo un aggiornamento | Script aggiunto prima degli altri in `ext_config.ini` | I nuovi script vanno in coda: i dati salvati seguono il numero dello script | Rimettere l'ordine di prima: i tempi tornano |
| Tempi di settore troppo corti o azzerati | Il `dt` di uno script si ferma a 0,2 s quando il gioco rallenta, e l'auto fa un salto | Usare `sim.currentSessionTime`, mai la somma dei `dt` | Riconoscere il ritorno ai box dalla distanza rispetto alla velocità |
| Le linee dei tempi non coincidono più con i traguardi | Le posizioni sono copiate nello script, che non era stato rifatto dopo aver spostato le porte | Rifare lo script a ogni rimontaggio: `gara/crono_metti.py` è in `finisci.sh` | `gara/crono_metti.py --solo-controllo`, anche in `controlli.sh`: scarto massimo 2 cm |
| Un testo salvato dallo script può tornare tagliato | I dati finiscono in un file `.ini`, dove il punto e virgola può valere come commento | Salvare numeri singoli, non elenchi in un testo | Una chiave per valore, come i record |
| Il gioco si blocca un attimo a ogni flash dei fotografi, anche con una scheda video potente | Probabile, non misurato: a ogni scatto l'app delle foto ridisegna tutta la scena alla qualità massima (`ac.GeometryShot`) e salva un'immagine da 1440 × 2560 | Niente lavori pesanti mentre si guida: foto e salvataggi solo dopo il traguardo. Provare gli effetti guidando, con il tempo di ogni fotogramma | Fotografi tolti: `gara/togli_fotografi.py`, che gira in `finisci.sh` |
| Pannello al 50 %: sullo sfondo chiaro sparisce tutto | Il gioco mescola i colori in luce lineare: metà trasparenza sul cielo quasi non si vede | Guardare il pannello in tutte le visuali, con il cielo dietro | Sfondo scuro a 0,78, che all'occhio sembra metà; scritte piene con un bordo scuro (`SHADE` e `say` in `gara/cronografo.lua`) |
| La notifica dei settori sparisce dopo il terzo | Limite del gioco, che non si può nemmeno colorare | Con più di tre settori prevedere un pannello proprio | `gara/cronografo.lua` |
| Un riquadro disegnato dallo script non si vede o è scuro | `render.quad` con una `ui.ExtraCanvas` | Usare subito `render.shaderedQuad` | Colori alla potenza 2,2 per `sim.whiteReferencePoint` |
| Una foto salvata dallo script non esiste | Gli script di una pista non possono scrivere file, e il gioco non dà errore | Controllare sempre che il file ci sia davvero | App Lua a parte |
| Le auto del computer arrivano troppo forte nei paesi | Il gioco ignora le velocità scritte in `fast_lane.ai` | Prevedere le frenate in `data/ai_hints.ini` | `[BRAKEHINT_n]` con valore sotto 1 (`assembla/aiuti.py`), da rifare ogni volta che cambia la linea |
| Le auto del computer spariscono nei tornanti | Il gioco riporta ai box chi resta sotto i 15 km/h per una decina di secondi | Scegliere avversari agili, con molto sterzo | Cambiare auto. Il carburante non c'entra: provato |
| Le auto del computer tornano indietro all'uscita dei box | Corsia box più corta di circa 140 m | Farla lunga almeno 140 m | Allungarla all'indietro |
| Le auto del computer si incastrano nelle decorazioni | Pannelli leggeri con un muro fisico | Solo gli oggetti pesanti hanno una collisione | Togliere la collisione e farli volare via con lo script |
| Detto «non si può», e invece si poteva | Provata una strada sola (`loadKN5`), non la configurazione | Prima di rinunciare provare script, configurazione e app | Vedi «Usare le auto del gioco nella pista» |
| Un oggetto tolto torna dopo il rimontaggio | Tolto a mano dalla pista finita, non nella catena | Ogni correzione è uno script agganciato a `rifai.sh` o `dopo_rifai.sh` | Aggiungere lo script e rimontare |
| Due luci lampeggiano insieme, e di giorno non si vedono | Stesso materiale e una sola regola in `ext_config.ini`; la forza era tarata di notte | Un materiale per luce e uno script che le accende a turno, con una forza per il giorno e una per la notte | `gara/lampeggio.lua`. Da spenta la plastica va scurita, se no al sole sembra accesa |
| Una luce che deve lampeggiare resta ferma | La regola di accensione stava nel blocco delle luci in galleria, che uno script riscrive a ogni montaggio | Ogni regola accanto alla luce che la usa | `prove/condizioni.py`: ogni CONDITION usata deve essere definita |
| Zig-zag del bus doppio e trattini a metà sotto l'asfalto dei golfi | Due script disegnavano la stessa fermata; l'asfalto dei golfi è stato posato dopo le righe | Un solo script per ogni segno, e appoggiarlo sulla superficie più alta | `prove/sepolti.py` elenca i segni coperti |
| Fermata di Grono con isola e golfi storti rispetto alla realtà | Ridisegnata sul vecchio disegno del gioco e su una foto col cantiere | Raddrizzare una foto aerea senza cantiere, leggere i punti in metri e disegnarli sopra la foto prima di costruire | Misure in `piega/bivio_punti.py`, controllo a griglia `prove/fermata_griglia.py` |
| Pezzi di fisica vecchi che restano dopo aver rilanciato uno script (scalino invisibile di 10 cm) | I pezzi venivano riconosciuti dalla forma nuova, non da quella che avevano prima | Ogni script tiene la lista dei propri pezzi (`piega/fisica_mie_*.json`) e li toglie prima di rimetterli | Rilanciare due volte e confrontare |
| L'asfalto a San Bernardino cambia di 1 cm senza volerlo | La toppa di giunzione si adatta a quello che c'è sotto | Quote della v1.4.0 tenute ferme in `cuciture/san_bernardino_v140.npy` | `prove/asfalto_uguale.py` dopo ogni montaggio |

### Prove e attrezzi

| Problema | Causa | Come evitarlo | Come risolverlo |
|---|---|---|---|
| Dopo una prova il gioco resta sulla pista di prova, con altre impostazioni | Prova interrotta da un limite di tempo esterno prima di rimettere i file | Il limite di tempo sta dentro lo script. Mai `timeout` attorno a una prova | `gioco/confronta_utente.py CARTELLA/prima --rimetti`, poi togliere solo la copia di prova |
| Misure e foto senza senso, impostazioni cambiate durante una prova | Due sessioni di lavoro aprivano lo stesso gioco nello stesso momento | Una prova alla volta: chiedere il turno e avvisare quando si è finito | Buttare i risultati e rifare la prova da soli |
| Un controllo dice «nessun difetto», ma non ha letto niente | Lo script non trovava i punti nel file e finiva senza errore | Ogni controllo stampa anche quanti punti o triangoli ha letto | Rifarlo e guardare quel numero prima di fidarsi |
| Lo script che rimette a posto cancella la pista installata | Cercava la cartella con il nome vero | Le prove usano sempre una copia con un altro nome; la pulizia tocca solo quel nome | Reinstallare dallo zip |
| Difetti visti nel visore che nel gioco non ci sono | Il visore è approssimato: montagne strappate, tetti sospesi, galleria nera | Prima di correggere guardare lo stesso punto nel gioco | Annullare la correzione. Al contrario, case bucate e asfalto fuori posto erano veri |
| I controlli dicono che va bene, ma guidando si salta | Il pilota automatico annotava una riga al secondo | Annotare ogni fotogramma l'accelerazione verticale | `gioco/guida_rh.py` con `FITTO=1`, poi `gioco/colpi.py` |
| Il pilota automatico tocca ostacoli senza motivo | Altri calcoli pesanti sullo stesso computer: i comandi arrivano in ritardo | Durante un giro nel gioco non far girare altro | Rifare il giro a computer libero prima di cercare un difetto nella strada |
| L'asfalto sparisce nelle foto di prova | Telecamera libera che taglia i primi 5 m | Impostarlo nello script delle foto | `ac.overrideCameraClipPlanes(0.1, 20000)` |
| Nelle foto mancano mappa, tempi e app | `ac.makeScreenshot` non contiene l'interfaccia | Per l'interfaccia usare una schermata di Windows | Rifare la foto a schermo sbloccato |
| Viene eseguito uno script vecchio al posto di quello nuovo | Due file con lo stesso nome in cartelle diverse | Nomi unici, o cartella indicata nell'importazione | Stampare `modulo.__file__` e rinominare |
| Il file non è cambiato, ma non c'è stato errore | In Windows un file aperto da un altro programma non si può sostituire | Dopo la scrittura rileggere data e contenuto | Chiudere chi lo usa e riprovare qualche volta con una pausa |
| Cambiano file che nessuno ha toccato | Copie fatte con collegamenti (hard link) | Scrivere un file nuovo, poi `os.replace` | `git status` li mostra; riprenderli da git |
| L'asse della strada cambia da solo: 7 punti in meno, cartelli spostati fino a 6 m | Uno script di prova importava `linea_tot.py`, che riscrive `tot.npz` appena viene importato | Uno script che scrive file lavora solo se lanciato, mai se importato (`if __name__=='__main__'`) | Riprendere `tot.npz` da `prove/base127`, confrontarlo con l'asfalto e rifare quello che è stato costruito nel frattempo |
| La pista peggiora a ogni passaggio | Correzioni applicate due volte sugli stessi file | Partire sempre dagli originali e scrivere in un'altra cartella | Ripartire dagli originali e rifare tutta la catena |

### Pubblicazione

| Problema | Causa | Come evitarlo | Come risolverlo |
|---|---|---|---|
| Nel gioco si vede la versione vecchia | Zip vecchio o cartella precedente rimasta | Scriverlo in cima alle note di versione | Cancellare le cartelle della pista e installare di nuovo |
| Release senza note | Titolo del changelog diverso dal tag | Usare lo stesso nome, per esempio `## v0.9.99` | Correggere le note a mano nella Release |
| La Release parte e fallisce | Tag inviato prima dei pezzi dello zip | Ordine fisso: ramo `consegna/v...`, poi `main`, poi il tag | Inviare i pezzi e rilanciare l'Action dalla pagina Actions |
| Chi scarica non trova l'app delle foto | L'app va in `apps/`, non in `content/tracks/` | Spiegarlo nel README e nelle istruzioni dentro lo zip | Copiare la cartella `apps` dello zip in `assettocorsa/` |
| Informazioni private negli script | Percorsi del PC, nomi, case di persone | Lo zip degli script si crea con un filtro che si ferma se ne trova | Togliere il file, rifare lo zip e controllare anche la storia di git |

### Dopo ogni modifica

1. Partire dalla base intatta e rifare tutta la catena, in quest'ordine: `righello/tutto.sh`, `rifai.sh`, `dopo_rifai.sh`, `prova_fisica.sh`, `finisci.sh`. Dalla v1.4.8 `finisci.sh` monta anche i cartelli (`segnali/`): i singoli passi sono stati provati, la catena intera con i cartelli non ancora. Alla prima volta confrontare il risultato con la v1.4.8 pubblicata.
2. Lanciare tutti i controlli (`controlli.sh`, circa un minuto) e confrontare i numeri con la versione pubblicata: conta che cosa è cambiato, non solo se passano.
3. Guardare nel gioco i punti modificati e quattro punti a caso, di giorno e di notte, accanto alla versione prima.
4. Fare un giro con il pilota automatico e leggere i colpi.
5. Controllare che i file di chi gioca (`race.ini`, `video.ini`, comandi) siano come prima.
6. Scrivere nel changelog anche quello che non è stato provato.

## Lavorare con più agenti AI

Le correzioni sono state fatte da più agenti in parallelo, uno per argomento. Che cosa ha funzionato:

- Una guida comune (coordinate, regole, attrezzi, come si consegna) e una scheda per ogni compito con le parole esatte di chi ha chiesto il lavoro, le foto, i
  confini della zona e un tetto di peso.
- Ogni agente scrive solo nella sua cartella e consegna un modulo che gira da solo. Uno solo unisce i pezzi e controlla l'insieme.
- Zone con un solo proprietario: dove due agenti toccano lo stesso muro, il secondo rovina il lavoro del primo.
- Gli attrezzi prima del lavoro: con un server di immagini veloce e misure affidabili ogni agente si corregge da solo.
- Chiedere sempre il numero di casi prima e dopo, le immagini di prova e l'elenco di quello che **non** è stato fatto.
- Il computer è il limite: pochi processi pesanti alla volta, ognuno sotto il minuto, con una coda comune.

Che cosa è andato storto:

- **Agenti che non si fermano.** Finito il compito continuavano a cercare altri difetti, consumando tempo e risorse. Nel compito va scritto dove finisce, quante prove si possono fare e che cosa consegnare; chi ha consegnato si chiude subito.
- **«Fatto» senza una prova.** Un agente riferisce quello che crede di aver fatto. Chi unisce i pezzi rilegge il file finale e guarda un'immagine prima di crederci.
- **Immagini fatte sulla versione sbagliata.** Una tavola mostrava un muro già tolto, perché partiva dalla pista vecchia. Ogni immagine deve dire da quale versione viene.
- **Richieste perse.** Con molte richieste in poche ore qualcuna si dimentica: tenere un elenco con le parole esatte e ricontrollarlo una voce alla volta prima di chiudere.
