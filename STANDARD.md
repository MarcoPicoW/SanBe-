# Standard delle strade grigionesi per Assetto Corsa

Regole comuni a tutte le tratte: Rossa – Hinterrhein (`SanBe-`), Thusis – Silvaplana (`Julier-`) e quelle che verranno. Lo stesso file sta in tutti i repo: **se si cambia in uno, si copia negli altri**.

Chi comincia una tratta nuova legge questo documento per intero, poi l'[HANDOVER di SanBe-](https://github.com/MarcoPicoW/SanBe-/blob/main/HANDOVER.md) (metodo, formati dei file, errori già fatti) e l'HANDOVER di `Julier-` (gli script più recenti). Qui c'è **che cosa** si deve ottenere, lì **come** si fa.

Se una regola sembra sbagliata per la strada nuova, si chiede all'utente. Non si cambia da soli.

## Indice

1. [Le sette regole che valgono sempre](#1-le-sette-regole-che-valgono-sempre)
2. [Ordine di lavoro per una tratta nuova](#2-ordine-di-lavoro-per-una-tratta-nuova)
3. [Strada e righe](#3-strada-e-righe)
4. [Cartelli stradali](#4-cartelli-stradali)
5. [Cartelli e decorazioni della gara](#5-cartelli-e-decorazioni-della-gara)
6. [Guardrail, ringhiere, muri, ponti, paletti](#6-guardrail-ringhiere-muri-ponti-paletti)
7. [Edifici: quali modellare meglio](#7-edifici-quali-modellare-meglio)
8. [Gallerie](#8-gallerie)
9. [Terreno, piante, acqua](#9-terreno-piante-acqua)
10. [Luci, notte, colori](#10-luci-notte-colori)
11. [Script, tempi, percorsi](#11-script-tempi-percorsi)
12. [Controlli obbligatori](#12-controlli-obbligatori)
13. [Lavorare con gli agenti e con l'utente](#13-lavorare-con-gli-agenti-e-con-lutente)
14. [Pubblicare, fonti, privacy](#14-pubblicare-fonti-privacy)

## 1. Le sette regole che valgono sempre

1. **Non inventare.** Guardrail, muri, cartelli ufficiali, edifici: solo se nella realtà ci sono. Tutto quello che è inventato appartiene alla gara e ne porta i colori, così non si confonde con il vero.
2. **Righelli, non banane.** La strada è dritta dove è dritta, in pianta e in altezza. Un'onda di pochi decimetri copiata dalla foto è un errore, qualche centimetro di differenza dalla realtà no.
3. **L'asfalto approvato non si tocca più.** Quando l'utente ha detto che la guida va bene, si cambiano solo contorni, righe e isole. Ogni consegna lo dimostra con un confronto automatico.
4. **Forma, corpo solido e nodo insieme.** Chi sposta o toglie un oggetto fa lo stesso con la sua collisione.
5. **Si giudica dal posto di guida**, a 1,15–1,2 m da terra, nei due sensi. Dall'alto non si vede se un cartello ne copre un altro.
6. **Si corregge lo script, non il modello finito.** Altrimenti il difetto torna al prossimo montaggio. Lo stesso errore in venti posti è una regola sbagliata, non venti difetti.
7. **«Fatto» vuol dire guardato.** Un'immagine e un numero per ogni correzione, e l'elenco di quello che non è riuscito.

In caso di dubbio decide la foto aerea di swisstopo; se mostra un cantiere si prende un anno precedente.

## 2. Ordine di lavoro per una tratta nuova

| Passo | Che cosa | Finito quando |
|---|---|---|
| 0 | Chiedere all'utente: inizio e fine, percorsi corti, nome e colori della gara, luoghi a cui tiene, foto sue | Le risposte sono scritte, con le parole esatte |
| 1 | Dati: terreno, superficie, foto aeree, edifici, OpenStreetMap. Prima di scaricare dire nomi, fonte e peso, e aspettare il sì | Tutto in `lavoro/`, fuori dal repo |
| 2 | Asse, larghezze, quote, pendenza trasversale; fisica e linea delle auto | **Un tratto di 1–2 km guidato nel gioco**, poi la strada intera senza colpi sopra 0,2 g |
| 3 | Terreno, piazzali, laterali | Nessun gradino dove arriva una gomma |
| 4 | Barriere lette tratto per tratto sulle foto, muri, ponti, gallerie | Nessun tratto deciso da una regola |
| 5 | Righe, isole, fermate, marciapiedi | Tavola foto aerea / pista per ogni paese |
| 6 | Case per livelli, poi edifici simbolo e luoghi dell'utente | Un'immagine per paese nei due sensi |
| 7 | Piante, sassi, acqua, montagne fino all'orizzonte | Fps misurati lungo tutta la strada |
| 8 | **Cartelli stradali, poi paletti, poi gara** | Ogni cartello visto da chi arriva |
| 9 | Luci, notte, tempi, auto posteggiate | Prova di giorno e di notte |
| 10 | Controlli, giro completo nel gioco, prova dell'utente, correzioni | L'utente dice sì |
| 11 | Pubblicazione | Solo dopo un suo via libera apposta |

Gli script si copiano dalla tratta più recente e si cambiano soltanto le **tabelle in cima** (paesi, limiti, gallerie, curve, tratti di muro). Se una regola nuova serve a una sola strada sta nella tabella, non nel codice.

Misure lungo la strada: metri dalla partenza (`s`) e distanza laterale (positiva a sinistra andando verso l'arrivo). Una sola misura in tutto il progetto: se ne esistono due, ogni elenco dice quale usa.

## 3. Strada e righe

### Forma

- Dall'asse misurato si ricavano rettilinei, archi e raccordi; poi larghezze e quote lisce. Ogni misura si fa sui dati originali, mai sulla strada già corretta.
- Larghezza minima 3,5 m, anche nelle strettoie e nelle chicane. Dove la strada passa fra le case la larghezza è lo spazio fra i muri, non fra le gronde viste dall'alto.
- Asfalti diversi, senza ripetizioni per almeno 500 m. Taglio netto fra asfalto vecchio e nuovo; sfumatura solo dove c'è davvero.
- Nei paesi si percorre solo la via principale; le laterali ci sono ma sono chiuse dalla gara.

### Righe

La foto dice **quale** riga esiste. **Dove passa** lo decide la regola.

| Riga | Regola |
|---|---|
| Mezzeria | Una sola curva dolce per tutta la strada, misurata come media dei due bordi. Trattini di 3 m ogni 9, ogni 6 nei paesi dove sono così |
| Continua | Solo dove c'è davvero, con 54 m di preavviso (6 m ogni 9) prima e dopo. Si apre per chi svolta |
| Bordi | Continui e paralleli alla mezzeria. Davanti alle laterali 1 m di riga e 1 m di vuoto. Nessuno nei paesi con il marciapiede |
| Bici | Trattini gialli di 3 m ogni 6, 1 m ogni 2 agli incroci |
| Isole, zebrature, frecce, arresti, strisce pedonali, zig-zag del bus | Disegnati a mano sulla foto raddrizzata, uno per uno, in un file per zona |

Quando non si sa come far proseguire una riga ci sono tre modi, in quest'ordine: **dritta**, in continuità con quella dopo; **semicerchio** con un raggio sensato rispetto ai bordi; **sinuosa** fino al prossimo punto conosciuto.

Un solo script per ogni segno. Le righe si posano dopo l'ultima modifica dell'asfalto e riflettono poco i fari, un po' di più su quello nuovo.

### Fermate, isole, marciapiedi

Prima si legge la foto raddrizzata in metri, si disegna sopra la foto, e solo dopo si costruisce. Ogni isola ha i suoi cartelli blu, girati verso chi arriva nei due sensi. Dopo, lampioni, panchine e cartelli vanno rimessi fuori da golfi e marciapiedi.

## 4. Cartelli stradali

Script di riferimento: `segnali_fai.py` (`Julier-`) e `segnali/fai.py` con `segnali/disegni.py` (`SanBe-`). Misure e figure vengono dall'ordinanza svizzera sulla segnaletica (OSStr, allegati 1 e 2), ridisegnate da noi.

### Che cosa si mette

Un cartello ufficiale si mette **solo se sulla strada vera c'è**. Le regole automatiche («ogni curva stretta», «prima di ogni discesa») hanno inventato centinaia di cartelli su tutte e due le strade, poi tolti.

Per sapere se c'è: limiti e confini dei paesi da OpenStreetMap, poi uno sguardo alle immagini stradali o al video dell'utente. Le immagini stradali si guardano soltanto: niente ritagli, niente copie.

### Misure

| Cartello | Misura | Note |
|---|---|---|
| Nome del paese | 0,70 × 0,50 m | Blu, scritta bianca. Nomi lunghi su due righe |
| Fine del paese (retro) | 0,70 × 0,50 m | Sopra il paese che finisce, sotto il prossimo con i chilometri |
| Limite di velocità | disco 0,60 m | Il 50 dei paesi porta «Limite generale» nel bordo rosso |
| Numero della strada | 0,21 m | Strada cantonale su fondo blu; autostrada su fondo rosso |
| Triangoli | lato 0,90 m | |
| Strada con precedenza | 0,50 m di lato, sulla punta | |
| Strisce pedonali, galleria, zona 30, parcheggio | circa 0,50 × 0,70 m | Parcheggio 0,50 × 0,50 |
| Fermata del bus | 0,45 × 0,45 m | |
| Pannelli di curva ufficiali | 0,70 × 0,70 m | Solo dove esistono |
| Preavviso con la mappa dell'incrocio | 2,0–2,5 × 1,6–1,9 m | Due pali. Le scritte non toccano le frecce |
| Freccia di direzione | 1,30 m, alta 0,35 o 0,58 | Una o due righe |
| Stato del passo | 1,2 × 1,7 m | |
| Nome del passo | 1,2 × 0,8 m | Con la quota |

- Carattere: Segoe UI Semibold, o un altro simile al carattere svizzero.
- Colori (RGB): blu 0,84,158 · rosso 206,24,30 · giallo 252,200,0 · verde 0,112,64 · bianco 246,246,244 · nero 20,20,22 · grigio del retro 128,130,132.
- Retro grigio con due traverse. Palo tondo di 6 cm.
- Testi nella lingua del posto, con i nomi veri. Niente marchi, niente stemmi.

### Come si posano

- Bordo inferiore a 1,40–1,75 m da terra, 0,5 m di spazio dal bordo della strada. Più in alto se davanti c'è un guardrail.
- All'entrata di un paese **un solo palo**: nome sopra, limite sotto. Sul retro la fine del paese e la fine del limite. Il limite si ripete a sinistra sulle strade principali, non nelle valli secondarie.
- Dove cambia il limite fuori dai confini di un paese, un palo per lato con due facce: davanti il limite di chi va, dietro quello di chi viene.
- Strisce pedonali: un cartello per senso, accanto alle strisce.
- Galleria: cartello **prima** dell'imbocco vero, misurato sul modello. Solo per le gallerie che ce l'hanno.
- Mai sull'asfalto di un incrocio, mai dentro un muro, mai nascosto dietro un guardrail, un lampione o un albero. Sul marciapiede solo un cartello che nella realtà sta lì e se non c'è altro posto.
- Nessun cartello copre quello dopo: si controlla la linea di vista da 50, 40 e 25 m.
- Il pannello sta fuori dalla carreggiata anche quando la strada è stretta.
- **Punto aperto, da chiedere all'utente:** in `SanBe-` il palo è solido e ferma l'auto, in `Julier-` ci si passa attraverso.
- Ordine: fisica della strada, **cartelli**, poi paletti (che lasciano liberi i 6 m davanti a ogni cartello), poi la gara.

### Nel gioco

I disegni stanno su più fogli (`segnale_0`, `segnale_1`…). I nomi **interi** di tutti i fogli vanno nella regola dei riflessi di `ext_config.ini`, altrimenti di notte i cartelli restano spenti.

Materiale delle facce (`ksPerPixel`), provato nel gioco al sole, all'ombra e di notte con i fari: ambiente 0,30, luce diretta 0,14, riflesso 0,03. Con 0,48 / 0,30 / 0,10 in pieno sole il blu di `SanBe-` diventava azzurro; in `Julier-`, in altre foto, restava giusto. Si controlla sempre con una foto al sole per ogni pista.

## 5. Cartelli e decorazioni della gara

Due famiglie che non si confondono mai: cartelli ufficiali da una parte, colori della gara dall'altra.

### Cartelli di curva

- 2,70 × 1,14 m (0,90 di frecce e 0,24 di fascia), tre frecce, cornice luminosa, colori della gara. Stanno all'esterno della curva.
- Dove servono. Si calcola la velocità d'arrivo e si mette il cartello se la curva è:
  - **stretta**: raggio sotto 60 m, più di 30°, e bisogna perdere più di 26 km/h;
  - **tornante**: raggio sotto 60 m e più di 80°;
  - **nascosta**: più di 20°, più di 14 km/h da perdere, e coperta per più del 60 % da 70 e 50 m.
- Uno per senso, girato verso chi arriva e visibile in tempo: almeno metà pannello da 70 a 15 m.
- Due vicini formano una V con la punta verso la strada, senza coprirsi.
- Mai sul marciapiede, mai nascosti da un guardrail (dietro la lama si può, se il pannello resta tutto sopra), mai doppi con un pannello vero. Se c'è un muro, appesi al muro senza cavalletto.
- Nessun corpo solido: se l'auto li tocca volano via.

### Il resto

- I nomi dei paesi della gara stanno solo sugli **striscioni alti**, mai su tabelle basse a lato.
- Transenne e striscioni bassi solo dove si vedono: dietro un guardrail si tolgono.
- Nomi inventati, nessun marchio. Testi nel gioco in inglese, cartelli stradali nella lingua del posto.
- Tabelloni dei settori grandi, ogni 5 km circa, con il solo tempo del settore. Sullo schermo: tempo totale, distacco e caselle colorate per settore.
- Niente fotografi lungo la strada: ogni scatto blocca il gioco. La foto ricordo si fa dopo il traguardo.
- Auto posteggiate in tutti i percorsi, con modelli nostri. Niente traffico.

## 6. Guardrail, ringhiere, muri, ponti, paletti

### Come si decide

Tratto per tratto sulla foto a 10 cm e sull'ombra, mai con una regola. Ogni tratto è una voce: lato, inizio, fine, tipo, distanza dal bordo, dubbio sì o no. I dubbi si dichiarano. Nessun guardrail sul lato a monte se la foto non lo mostra.

| Sigla | Tipo | Quando |
|---|---|---|
| G | Lama a doppia onda su paletti nel terreno, alta 75 cm, un paletto ogni 2 m | Il caso normale |
| GC | La stessa su cordolo di cemento | Quando si vede il cordolo, o il terreno dietro cade di oltre 50 cm |
| R | Ringhiera di tubi, 1,05 m | Paesi, marciapiedi, ponticelli |
| P | Pilastrini o sassi con stanga o tubi | Strade vecchie, tornanti |
| L | Corrimano di legno | Dove la foto lo mostra |
| M | Muretto basso | |
| C | Solo cordolo | |
| Ponte | Montanti inclinati di 1,05 m, corrente rettangolare in alto, lama davanti | Ponti moderni |

### Regole

- Sopra un guardrail normale **non c'è nessun tubo**.
- I pezzi vicini diventano un nastro solo, con quota e distanza lisce. Le punte scendono a terra; i muri finiscono con una testata.
- Un guardrail solo per lato: se ce ne sono due, resta quello vero.
- Ogni tubo ha un montante entro 2,6 m. Ogni palo prende la quota del terreno sotto di lui.
- Sul ponte la barriera si ferma all'incrocio e gira nella laterale.
- Dove non c'è niente sul ciglio, una barriera invisibile impedisce di cadere fuori dal mondo.

### Muri

- I muri di pietra a monte sono inclinati **5:1**, quelli a massi 4:1. Arretrando la cima arretrano anche terreno, piante e collisione.
- Ogni muro è un volume chiuso e scende sotto il terreno. Le file di pietre seguono la strada.
- La testa del muro segue la curva della terra dietro. La striscia di terra sopra scende in pendenza ai due capi: un capo verticale prende il materiale della roccia e sembra una lama di pietra.
- Texture grandi, con punto di partenza diverso per ogni muro. Cemento solo nei tratti moderni.

### Ponti

Prima l'elenco dei ponti, poi il terreno: altrimenti il rilievo li riempie. Impalcato, spalle, arco o travi, torrente che passa sotto.

### Paletti bianchi e neri

A coppie, fuori dai paesi, secondo la norma: 9 m di distanza nei tornanti stretti, 13 a raggio 50, 18 a 100, 28 a 200, 40 a 400, 50 in rettilineo. Mai in galleria, sui ponti, agli incroci, davanti ai muri o ai cartelli, mai sull'asfalto. Riflettono forte: rettangolo davanti, due cerchi dietro.

## 7. Edifici: quali modellare meglio

### Il livello lo decide la distanza dall'asfalto

| Livello | Distanza | Che cosa ha |
|---|---|---|
| 4 | fino a 14 m | Finestre, imposte, porte e davanzali in rilievo, gronde, camini, balconi, zoccolo |
| 3 | fino a 60 m | Come sopra, con meno pezzi piccoli |
| 2 | fino a 400 m | Forma vera, tetto vero, finestre disegnate |
| 1 | fino a 1500 m | Forma e tetto |
| 0 | oltre | Niente |

Si tengono solo le case che dalla strada si vedono. Conta quello che si vede insieme, non il totale.

### Si sale di livello, e si rifà a mano, se l'edificio è

1. **un simbolo del paese**: chiesa, castello, stazione, ostello, albergo, distributore, diga, viadotto, centrale;
2. **in fondo a un rettilineo o all'esterno di un tornante**, dove lo sguardo va per forza;
3. **in un punto lento**: strettoie, chicane, partenza, arrivo. Lì si vede tutto;
4. **fatto in un modo che la scatola non rende**: portici, archi, muri di sasso, tronchi, tetti di piode, scale esterne;
5. **indicato dall'utente**, per qualunque motivo. I luoghi di famiglia si fanno bene e non si tolgono mai.

Un edificio che non rientra in questi casi resta al livello della sua distanza. Il tempo va prima alla strada e ai primi 10 m ai lati.

### Come si fa

- Forma e altezze da swissBUILDINGS3D, colore del tetto dalla foto aerea, camini dal modello di superficie.
- Le foto servono per **misurare**: la facciata si ridisegna. Mai una foto incollata al muro.
- Edifici simbolo: si ricava la camera da 3–4 foto, si rifà la stessa inquadratura nel gioco, si confrontano le due finché proporzioni e numero di finestre tornano.
- Prima di costruire una casa controllare sulla foto che ci sia ancora: il catasto può essere più vecchio.
- Dalle case non si tolgono facce per alleggerire. I retro hanno finestre.
- Case di sasso in sasso, case di legno in legno. Niente asfalto fino al muro nei centri storici con selciato.
- Niente autorimesse interrate sospese, niente assi di gronda incollate ai muri, niente camini sotto il tetto del vicino.
- Gronda e rovescio del tetto si fermano dove comincia una casa più alta, altrimenti una striscia scura passa davanti alle finestre del vicino.
- Ogni casa abitata ha una porta, con la soglia alla quota del suolo. Su piazzali e laterali la quota è quella dell'asfalto, non del rilievo.

## 8. Gallerie

Il modello è la galleria della Val Calanca in `SanBe-`. L'utente l'ha scelta per tutte le strade.

- Imbocco in pietra con anello di cemento; primi metri di cemento liscio; poi roccia spruzzata; marciapiedi bassi; una lampada ogni 20 m, con buio fra una e l'altra.
- Testata alta al massimo 1,5 m sopra il vano. Fra anello e roccia c'è una spalletta che va avanti circa 3,5 m dall'imbocco, bassa in fondo: più corta lascia una scheggia di cielo.
- Il marciapiede esiste anche nella fisica, altrimenti la ruota cade fra asfalto e muro.
- Un guscio nascosto fa ombra, e il buio per punto si calcola **per ultimo**, dopo ogni modifica ai modelli.
- Piazzole, torrenti e cartelli si fermano prima del vano. Cassetta SOS dentro, se fuori c'è roccia.

## 9. Terreno, piante, acqua

- Foto a 10 cm vicino alla strada, maglia larga lontano, montagne fino all'orizzonte vero. Neve sopra i 1700–2000 m solo dove è stata chiesta.
- Il terreno arriva al bordo dell'asfalto alla stessa quota. Due maglie vicine hanno gli stessi vertici su tutto il confine, anche a metà lato: altrimenti si apre una fessura di cielo.
- Il confine fra roccia e prato è una curva morbida, non il bordo dei triangoli. Niente macchie di roccia isolate sotto 45 m².
- Dalle foto si tolgono ombre, auto, bruciature della ghiaia e verdi fosforescenti.
- Alberi in 3D fino a 20 m, in 2D fino a 200 m, poi solo terreno. Specie, altezza e posto dai dati.
- Nei cespugli conta la chioma: nessuna foglia sulla corsia. Nessuna pianta sospesa.
- Ogni oggetto ha un `lod_out` maggiore di 0.
- Fiumi e laghi hanno l'acqua, in movimento.
- Le foglie trasparenti vicine alla strada costano più dei triangoli: misurare gli fps prima di togliere. Si alleggerisce dove si va forte, mai nei paesi e nei tornanti.

## 10. Luci, notte, colori

- I toni dei materiali stanno in una tabella sola (`toni.py`). Valori di partenza, ambiente / luce diretta: asfalto 0,13–0,15 / 0,11–0,13; righe 0,15 / 0,145; cemento 0,23 / 0,19; intonaci 0,18–0,23 / 0,175–0,225. Si tarano nel gioco, accanto a una pista già pubblicata, con sole, nuvole e notte.
- Lampioni: posti veri dove sono noti, altrimenti uno ogni 36 m nei paesi, e lo si dichiara.
- Finestre accese con pannelli luminosi e un'immagine della stanza, a gruppi che si spengono in orari diversi: 12 gruppi e 7 luci vere al massimo.
- Riflettono i fari: paletti molto, cartelli bene, righe poco.
- Una luce che lampeggia ha il suo materiale, la sua regola e una forza per il giorno e una per la notte.

## 11. Script, tempi, percorsi

- Pista da fare da soli, a tempo. Ogni percorso ha Uphill e Downhill.
- I modelli pesanti stanno una volta sola, nella cartella della strada intera; i percorsi corti li leggono da lì.
- Gli script nuovi vanno **in fondo** a `ext_config.ini`: in mezzo fanno sparire i tempi salvati.
- I tempi si leggono da `sim.currentSessionTime`. Le linee dei tempi coincidono con i portali entro 2 cm.
- Mentre si guida niente lavori pesanti: né foto né salvataggi.
- La mappa mostra circa 100 m davanti all'auto.
- Un file Lua si prova fuori dal gioco prima di aprirlo.

## 12. Controlli obbligatori

Ogni tratta ha un `controlli.sh` che li lancia tutti in un paio di minuti. Ogni controllo stampa anche **quanti punti ha letto**: zero letti non è un esito buono.

| Ambito | Che cosa si controlla |
|---|---|
| Asfalto | Uguale alla versione approvata; nessun gradino o buco su tutta la larghezza; nessun doppio strato nella stessa maglia fisica |
| Carreggiata | Libera fino a 4,2 m di altezza; nessun paletto, cartello o cespuglio dentro |
| Linea delle auto | Sempre sopra l'asfalto, lontana dai muri |
| Righe | Nessuna sepolta, sospesa, troppo corta o doppia |
| Barriere | Doppie, tubi senza montante, pali sospesi, muri aperti, collisione presente |
| Cartelli | Visibili da chi arriva, girati giusti, nessuno che ne copre un altro, nessuno in mezzo a marciapiedi o incroci |
| Case | Muri mancanti, facce rovesciate, case sospese |
| Terreno | Cielo visto dal posto di guida, buchi, strappi |
| File | Numeri non validi, texture mancanti, modelli non elencati, `CONDITION` non definite |
| Peso | Triangoli in vista e fps lungo tutta la strada |

I numeri della volta prima si conservano e si confrontano. Se uno sale si guarda il posto, non si alza la soglia.

Un difetto trovato dall'utente diventa un controllo automatico. Un avviso si guarda nel gioco prima di correggere: il visore sbaglia su montagne lontane, tetti e gallerie.

Nel gioco: giro completo nei due sensi, di giorno e di notte, su una **copia** della pista con un altro nome. Dopo la prova i file di chi gioca tornano com'erano.

## 13. Lavorare con gli agenti e con l'utente

### Agenti

- Una sessione coordina: solo lei monta la pista, apre il gioco, usa git e cambia i file comuni.
- Tre fasi: **cercare** (sola lettura, elenco con chilometro, lato, immagine), **correggere** (ognuno solo i suoi file), **verificare** (un agente che non ha corretto niente).
- Ordine delle correzioni: strada, barriere e muri, terreno, righe e marciapiedi, case, cartelli, luci.
- Nel compito c'è scritto dove finisce. Chi ha consegnato si chiude subito.
- Un lavoro pesante alla volta: il PC ha 15 GB e il gioco ne usa 6.
- Più sessioni sullo stesso computer chiedono il turno prima di aprire il gioco e avvisano alla fine.

### Utente

- Rispondere in italiano, in breve. Mandare ogni tanto una bella immagine di come procede.
- Posizioni in chilometri, lato e nome del posto.
- **Installare, fare commit, pubblicare, scaricare: solo dopo il suo sì**, chiesto ogni volta.
- Le sue richieste si tengono in un elenco con le parole esatte e si ricontrollano una per una prima di chiudere.
- Le sue foto si guardano soltanto: mai nel repo, mai pubblicate.
- Non toccare le sue impostazioni di gas, freno, sterzo e grafica.
- Alla fine una tavola prima / dopo e l'elenco di quello che non è riuscito.

## 14. Pubblicare, fonti, privacy

- Nel repo gli script, i documenti e le immagini del gioco. La pista si scarica dalla Release, in uno zip solo con tutti i percorsi.
- Ordine: changelog, HANDOVER con gli errori nuovi (sempre, senza che venga chiesto), ramo `consegna/vX`, `main`, tag.
- Fonti da citare: © swisstopo (swissALTI3D, SWISSIMAGE, swissSURFACE3D, swissBUILDINGS3D, swissTLM3D), © OpenStreetMap contributors (ODbL), Poly Haven (CC0), e quelle proprie della tratta.
- Niente marchi, stemmi ufficiali, targhe, nomi di persone. Niente modelli di auto del gioco o di mod.
- Negli script pubblicati niente percorsi del PC, case di privati o luoghi di famiglia riconoscibili: un filtro ferma lo zip se ne trova.

## Quando si cambia questo documento

Una regola entra qui quando l'utente l'ha chiesta o approvata e vale per tutte le strade. Errori, cause e rimedi vanno invece nell'HANDOVER della tratta. Dopo ogni modifica si copia il file negli altri repo.
