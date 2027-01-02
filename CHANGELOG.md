# Versioni

## v1.4.8

**Cartelli stradali rifatti.** Un solo download, `rossa_hinterrhein.zip`, con le cinque piste e l'app delle foto. Cancellare prima le cinque cartelle della versione vecchia. Serve Custom Shaders Patch (provata con la 0.2.11).

L'asfalto è identico a quello della [v1.4.7](https://github.com/MarcoPicoW/SanBe-/releases/tag/v1.4.7).

**Cartelli**
- Tolti molti cartelli ufficiali che sulla strada vera non esistono, e messi 149 cartelli nuovi: nomi dei paesi, limiti, strisce pedonali, preavvisi di incrocio, indicatori di direzione, gallerie, stato del passo e strade laterali.
- I limiti di velocità seguono i dati di OpenStreetMap. Il limite sta sotto il nome del paese, sullo stesso palo.
- I preavvisi mostrano la mappa dell'incrocio.
- Misure e disegni seguono le norme svizzere. I colori restano pieni anche al sole e di notte i cartelli rispondono ai fari.

**Regole comuni**
- Nel repo c'è [STANDARD.md](https://github.com/MarcoPicoW/SanBe-/blob/main/STANDARD.md): le regole per cartelli, righe, barriere, case e controlli, uguali per tutte le tratte.

**Da sapere**
- I pali dei cartelli sono solidi: chi taglia una curva può toccarli. Stanno ad almeno 55 cm dal bordo della strada.
- Provata nel gioco sui tratti con i cartelli, in salita e in discesa. Un giro intero con questa versione non è stato fatto.
- Due tetti hanno ancora un difetto: a Grono (km 18,5) e a Mesocco (km 36,4).
- I tempi migliori già fatti restano.

## v1.4.7

**Via i fotografi, tempi più in alto.** Un solo download, `rossa_hinterrhein.zip`, con le cinque piste e l'app delle foto. Cancellare prima le cinque cartelle della versione vecchia. Serve Custom Shaders Patch (provata con la 0.2.11).

Strada, paesi e cartelli sono quelli della [v1.4.5](https://github.com/MarcoPicoW/SanBe-/releases/tag/v1.4.5).

**Tolto**
- I tre fotografi a bordo strada e i loro flash, in tutte e cinque le piste: a ogni scatto il gioco si bloccava un attimo, anche con schede video potenti.

**Pannello dei tempi**
- Sta in alto al centro, sopra la strada.
- Lo sfondo è mezzo trasparente. Scritte e colori restano pieni, con un bordo scuro sottile per leggerli anche contro il cielo.

**Da sapere**
- La causa probabile dei blocchi è l'app delle foto ricordo, che a ogni flash ridisegnava tutta la scena. Non è stata misurata guidando.
- L'app salva ancora una foto al traguardo, e lì il gioco può fermarsi un attimo. Per evitarlo basta cancellare `assettocorsa/apps/lua/sb90_photos`: le piste funzionano anche senza.
- I tempi migliori già fatti restano.
- Il pannello e la pista senza fotografi sono stati provati nel gioco ad auto ferma. Un giro intero con questa versione non è stato fatto.

## v1.4.6

**Tempo totale sullo schermo.** Un solo download, `rossa_hinterrhein.zip`, con le cinque piste e l'app delle foto. Cancellare prima le cinque cartelle della versione vecchia. Serve Custom Shaders Patch (provata con la 0.2.11).

Strada, paesi e decorazioni sono quelli della [v1.4.5](https://github.com/MarcoPicoW/SanBe-/releases/tag/v1.4.5): cambiano solo i tempi.

**Pannello dei tempi**
- Alla fine di ogni settore compaiono due righe, il settore e il totale dalla partenza, ognuna col suo distacco.
- Sotto c'è una casella per ogni settore del percorso, colorata man mano che si passa.
- Il totale si confronta col proprio giro migliore nello stesso punto.
- Sfondo scuro pieno e pannello più grande: si legge anche contro il cielo.
- Prima volta con un'auto: il distacco è in bianco, perché il confronto è con un'altra auto.

**Corretto**
- Le linee che fermano il tempo coincidono di nuovo con i traguardi. Nella v1.4.5 erano spostate fino a 3 metri.

**Da sapere**
- I tempi migliori già fatti restano. Il distacco dal totale lungo la strada compare solo dopo un primo giro completo con questa versione.
- Il riquadro del distacco resta vuoto la prima volta che si percorre un settore.
- I tabelloni sulla strada non sono cambiati: mostrano il tempo del settore.
- Il pannello è stato provato nel gioco su un tratto corto. Un giro intero con questa versione non è stato fatto.

## v1.4.5

**Righe, paesi e cartelli in ordine.** Un solo download, `rossa_hinterrhein.zip`, con le cinque piste e l'app delle foto. Cancellare prima le cinque cartelle della versione vecchia. Serve Custom Shaders Patch (provata con la 0.2.11).

L'asfalto su cui si corre è quello della v1.4.0: cambiano solo il raccordo all'entrata di Mesocco, ora in un pezzo solo, e l'isola rialzata poco più avanti.

**Righe e isole**
- Da Mesocco in su le righe sono dritte e continue, rotonde nei tornanti, e seguono la mezzeria vera della strada anche ai bivi e sui ponti.
- Sull'asfalto nuovo le righe riflettono i fari più che su quello vecchio.
- Isole spartitraffico con le loro righe e i cartelli gialli.

**Cartelli di gara**
- Cartelli di curva rivolti verso chi arriva, nei due sensi: due cartelli vicini formano una V e non si coprono più.
- Doppio cartello alla curva sopra il fiume in Calanca, con due luci arancioni che si accendono a turno, di giorno e di notte.
- Via i pannelli bassi e gli striscioni nascosti dietro i guardrail.

**Paesi**
- Grono: casa coi portici, casa con l'arco, incrocio della Calanca con il ponte vecchio, muro dietro il marciapiede.
- Grono, bivio per la Calanca: fermata del bus rifatta dalla foto aerea, con i golfi, l'isola a righe, gli zig-zag e le strisce pedonali veri.
- Lostallo: golfo del bus, piazza, pensilina di vetro e fontana in gneiss. La stessa pensilina alle altre fermate della Mesolcina.
- Mesocco: gradini di pietra con i sanpietrini contro le case del centro.
- Niente più lampioni, panchine e cartelli in mezzo a marciapiedi e golfi.
- Fra Lostallo e Soazza, vicino alla centrale elettrica, qualcuno guarda male chi passa.

**Barriere**
- Via i guardrail doppi, i tubi e le staccionate sospesi; pilastrini di granito più fini.
- Via i paracarri dove c'è un muro subito a lato.

**Da sapere**
- `HANDOVER.md` ora spiega 81 errori: causa, come evitarli e come risolverli.
- Frame al secondo quasi come nella v1.4.0: da 0 a 2 in meno in quasi tutti i 12 punti misurati sul portatile di prova, fino a 4 in meno a Lostallo di notte.
- La fermata di Grono e le luci alla curva sono state guardate nel gioco con foto di giorno e di notte. Un giro intero con questa versione non è stato fatto.
- All'entrata di Mesocco, salendo, resta una gobba leggera che si sente sopra i 110 km/h.

## v1.4.0

**Luci accese di notte.** Un solo download, `rossa_hinterrhein.zip`, con le cinque piste e l'app delle foto. Cancellare prima le cinque cartelle della versione vecchia. Serve Custom Shaders Patch (provata con la 0.2.11).

L'app delle foto ricordo non è cambiata: chi l'ha già installata con la v1.3.0 non deve rifare niente. Per chi non ce l'ha, le istruzioni sono nel [README](https://github.com/MarcoPicoW/SanBe-#foto-ricordo-app-a-parte).

**Di notte**
- Circa 6400 finestre illuminate in 1800 case, con le stanze che si intravedono dietro i vetri. Si accendono poco alla volta al tramonto e si spengono a orari diversi, soprattutto fra le 22 e l'una. Qualcuna resta accesa tutta la notte.
- Bar, ristoranti e alberghi illuminati fino a circa le due, con la luce che esce sulla strada.
- Una lampada accesa alle cascine e alle stalle lungo la strada.
- Catarifrangenti dei paracarri che brillano forte alla luce dei fari, davanti e dietro. Le righe della strada riflettono appena.

**Da sapere**
- Nei paesi di notte il gioco lavora un po' di più: circa 1 millesimo di secondo per immagine sul portatile di prova (da 42 a 40 fps).
- Le luci sono state provate nel gioco con foto di giorno, di sera e a notte fonda, su tre delle cinque piste. Un giro intero guidato di notte non è stato fatto.
- `HANDOVER.md` ora spiega 66 errori: causa, come evitarli e come risolverli.
- All'entrata di Mesocco, salendo, resta una gobba leggera che si sente sopra i 110 km/h.

## v1.3.0

**Strade dritte, marciapiedi nei paesi e foto ricordo.** Un solo download, `rossa_hinterrhein.zip`, con le cinque piste e l'app delle foto. Cancellare prima le cinque cartelle della versione vecchia. Serve Custom Shaders Patch (provata con la 0.2.11).

**L'app delle foto si installa a parte:** copiare la cartella `apps` dello zip in `assettocorsa/`, accanto a `content`. Le piste funzionano anche senza. Istruzioni nel [README](https://github.com/MarcoPicoW/SanBe-#foto-ricordo-app-a-parte).

**Strada**
- Tutta la strada è ridisegnata con rettilinei, archi e raccordi: niente più onde, né di lato né in altezza. Dritti anche righe, cordoli e passaggi pedonali; rotonde le righe nei tornanti.
- Terreno e asfalto allo stesso livello: si possono tagliare le curve senza gradino.
- Tornanti a nord di San Bernardino riportati sul tracciato vero, ultime due curve prima di Hinterrhein rifatte e lisce.
- Lungo i muri non c'è più il fosso in cui una ruota restava incastrata.

**Paesi**
- Circa 8 km di marciapiedi, dove ci sono davvero, con golfi delle fermate su cui si può correre.
- Piazze e cortili di Grono, Leggia, Cama e Sorte asfaltati fino ai muri; centro di Mesocco in selciato.
- Facciate più vicine a quelle vere e case senza più buchi nei muri.

**Gara**
- Foto ricordo verticali con percorso, tempo, meteo, ora e tenuta dell'asfalto (app SB90 Photos).
- Cartelli di curva grandi e illuminati al posto delle frecce piccole.
- Striscione sopra la strada anche a Buseno, come negli altri paesi.

**Luce e paesaggio**
- Galleria della Val Calanca rifatta e buia, con le lampade accese. Coni di luce sotto i lampioni.
- Acqua in Calancasca, Moesa e Reno.
- Muri, guardrail e paracarri del passo rivisti; roccia a lato della strada sopra San Bernardino.
- Chiusi più di 500 buchi nei muri di sostegno.

**Nel gioco**
- La mappa del gioco è più nitida e ravvicinata.

**Da sapere**
- All'entrata di Mesocco, salendo, resta una gobba leggera che si sente sopra i 110 km/h.

## v1.2.5

**Un solo download: `rossa_hinterrhein.zip`, con dentro tutte e cinque le piste.** La vecchia pista Mesocco – San Bernardino non è più nel pacchetto: quel tratto fa già parte della strada intera e di tre delle piste corte. Chi ha la v1.2.0 cancelli prima le cinque cartelle. Serve Custom Shaders Patch (provata con la 0.2.11).

**Tempi e settori**
- Il tempo compare sullo schermo dopo ogni settore, non più solo dopo i primi tre.
- Colori: viola il più veloce di tutti, verde meglio del proprio tempo, giallo più lento, bianco senza confronto. Valgono anche per i tabelloni lungo la strada.
- Pause e scatti del gioco non azzerano più i tempi e non li accorciano. I tempi migliori dei settori ripartono da zero.

**Decorazioni della gara**
- Si attraversano senza danni: cartelli, bandiere, transenne e striscioni volano via, le balle di fieno si disfano in pezzi e paglia.
- Tre fotografi in ginocchio, col flash quando passa un'auto.
- Cartelli "Road closed" nuovi, nei colori della gara.
- Niente più oggetti sulla carreggiata nei tornanti dopo Mesocco. Frecce di curva ridotte da 112 a 24, tutte blu e gialle.

**Strada**
- Rossa: tolti il buco dopo la linea di partenza e la gobba, asfalto liscio in tutta la zona. Lisciata anche l'entrata del piazzale di Hinterrhein.
- Asfalto più scuro e senza riflessi abbaglianti.
- Galleria della Val Calanca buia, con le lampade accese.
- Paracarri a distanza regolare secondo la curva, più fitti nei tornanti e più radi in rettilineo.

**Paesi e case**
- Distributori di Grono e Cama rifatti.
- Lostallo: bordi della strada ripuliti.
- Cartelli bianchi con il nome del paese in Val Calanca sostituiti con quelli blu.
- Tetti sporgenti con i loro pilastri, piante che uscivano dai muri tolte.

**Prestazioni**
- Fra Mesocco e San Bernardino alberi più leggeri in seconda fila e meno erba doppia: da 23-31 a 31-38 fps in undici punti misurati su un portatile con grafica integrata.
- Meno dettagli a bordo strada dove si passano i 130 km/h.

## v1.2.0

**Pista nuova: Rossa – Hinterrhein, 66 km.** Si scarica a parte, come `rossa_hinterrhein.zip`. La pista Mesocco – San Bernardino (`mesocco_san_bernardino.zip`) è la stessa della v1.1.0: chi l'ha già non deve riscaricarla. Serve Custom Shaders Patch (provata con la 0.2.11).

**Percorsi**
- Cinque circuiti, ognuno nei due sensi: Rossa – Hinterrhein (66,1 km), Grono – Rossa (18,0 km), Grono – Passo del San Bernardino (40,2 km), Mesocco – Hinterrhein (29,7 km), San Bernardino – Hinterrhein (15,6 km).
- 52 km di strada nuova: Val Calanca, Grono, bassa e media Mesolcina, il passo del San Bernardino (2066 m) e i tornanti fino a Hinterrhein, ricostruiti dai rilievi ufficiali con le larghezze vere.
- Settori lunghi al massimo 5 km, ognuno con la linea a terra, la tenda dei cronometristi e un tabellone luminoso con il tempo.
- Pista per correre da soli contro il tempo, in Hotlap o Practice: la strada in partenza è troppo stretta per una gara con tante auto.

**La gara**
- "San Bernardino 90", corsa inventata: portale di partenza con il semaforo, griglia numerata, podio, bandiere, cartelli e striscioni. Balle di fieno dove una strada laterale è chiusa.
- Chicane di balle di fieno in Piazza Nuova a Grono, larga almeno 3,5 m.

**Luoghi**
- Rifatti a uno a uno: i ponti di Arvigo e Buseno, i viadotti della vecchia ferrovia a Soazza, il castello di Mesocco illuminato di notte, le cave e il lago sul passo, l'ospizio, i camini di ventilazione della galleria, il ponte di pietra di Hinterrhein.
- Alcune differenze sono volute: la scuola di Grono è un autosilo, a Lostallo l'edicola ospita una Venere, a Buseno c'è una diligenza postale, sotto il castello l'autostrada non si vede.

**Strada e grafica**
- Asfalti diversi lungo il percorso, senza ripetizioni per almeno 500 m.
- Il dettaglio segue quello che si vede dalla strada: più fitto vicino, più leggero lontano.
- Auto posteggiate anche nei paesi nuovi.

**Da sapere**
- Con un PC medio gli fps scendono sotto i 30 fra Mesocco e San Bernardino: abbassare Occupied spaces aiuta.
- A Rossa, subito dopo la linea di partenza, l'asfalto ha un buco sul lato sinistro e una gobba: saranno corretti nella prossima versione.
- Le scritte dei settori del gioco si fermano al terzo: fanno fede i tabelloni e i tempi sullo schermo della pista.

## v1.1.0

**Da questa versione serve Custom Shaders Patch** (provata con la 0.2.11). I percorsi sono divisi in tre circuiti: cancellare la vecchia cartella prima di installare e copiare tutte e tre le cartelle nuove.

**Circuiti e gioco**
- Tre circuiti separati: Mesocco – San Bernardino, Mesocco – Pian San Giacomo, Pian San Giacomo – San Bernardino, ognuno con Uphill e Downhill. Nomi, descrizioni e messaggi nel gioco in inglese.
- Auto parcheggiate in 304 posti veri, letti nella foto aerea e sorteggiati a ogni partenza: non si sa mai se un posteggio è libero. Sono solide: chi le urta le sposta e prende la spinta. Quante sono, e se fermano l'auto, si sceglie nelle impostazioni.
- 922 paracarri al posto di 333, dove sono davvero: si piegano o si spaccano e volano via senza fermare l'auto.
- 104 lampioni veri al posto dei 50 messi a caso, accesi di notte come le pensiline e le vetrine.
- Piazzale dei camion di San Bernardino, dopo l'arrivo, per le sgommate: 4504 m² di asfalto piano, raggiungibile guidando dalla cantonale.

**Strada**
- Asfalto da gara su tutto il piazzale della stazione di Mesocco fino alla cantonale e, a San Bernardino, dalla cantonale a tutto il distributore, oltre l'arrivo. Le gobbe passano da 21–25 mm a 1 mm.
- 28.152 m² di piazzali, posteggi e stradine lisciati: lo scarto medio passa da 45 a 7 mm.
- Fine di Mesocco con l'isola in mezzo alla strada, il passaggio pedonale e il marciapiede tondo; larghezze e righe prima di Pian San Giacomo come nella foto aerea.
- Ponte nuovo dopo Pian San Giacomo spostato sull'asse vero, con le spalle di cemento, la scogliera e il greto.
- Segni di gomme in 48 curve, lastre di pietra all'interno di 24 tornanti, tombini e toppe.
- Ringhiere svizzere (cordolo basso, nastro a doppia onda, corrimano a tubo) al posto dei muretti con ringhiera; pilastrini di pietra con la stanga di legno; tolti i guardrail che nella realtà non ci sono.
- Cartelli svizzeri: inizio delle località, curva pericolosa, doppia curva prima del ponte, tre frecce solo sulle due curve cieche a 7,0 e 8,6 km da Mesocco, una accanto all'altra sul bordo.

**Muri**
- Texture fotografiche con rilievo su tutti i 198.200 m² di muri: 20 strisce lunghe 32 m al posto di 17 texture disegnate.
- I muri di sostegno a monte sono inclinati come quelli veri (26 tratti, 1019 m); prima erano tutti a piombo.
- Tolto il muro inesistente a 3,9 km da San Bernardino. Quattro accessi chiusi da un muro ora sono aperti.

**Paesi**
- Rifatti dalle foto: piazza del Coop e fine del paese a Mesocco; ponte ad arco, fermata del bus, bar e fattoria a Pian San Giacomo; casa con il garage nel muro a 2,4 km da San Bernardino; ostello di San Bernardino con la sua strada d'accesso.
- 171 chalet con zoccolo, doghe, mensole, persiane e gerani sui balconi; tetti di piode.
- Fiori, tavolini, ombrelloni, orti, biciclette, insegne e altri 850 oggetti nei paesi. Tutte le scritte sono inventate.
- Scale, muretti, fioriere e altri oggetti ora sono solidi: la superficie di case che un'auto attraversava entro 8 m dalla strada passa da 208 a 11 m².

**Natura**
- Montagne fino all'orizzonte vero, a 20 km, con la neve dai 1700 m nei versanti in ombra e dai 2000 m al sole.
- 26.000 pietre e legni in più, scarpate di roccia e di terra con rilievo vero, bordo della strada con ghiaino e muschio.
- Tolte dal terreno le macchie nere del bosco, che erano ombre rimaste nella foto aerea; i pini lontani non finiscono più con un taglio dritto.
- Felci, erba alta, noccioli, rovi che pendono dai muri e 385 alberi nuovi; tolte le macchie d'erba piatte ai bordi.

**Altro**
- Luce dei materiali tarata nel gioco: l'asfalto è più scuro del cemento, le pietre chiare non sono più bianche.
- `HANDOVER.md` ampliato: fonti, metodo, Custom Shaders Patch, prove automatiche nel gioco, errori e consigli.

## v1.0.0

Pulizia degli errori di grafica su tutta la strada. Carreggiata, linee AI, partenze, traguardi e settori restano quelli di prima.

- Strada: chiuse le fessure e il solco scuro fra asfalto e terreno, tolte quasi tutte le punte di asfalto contro i muri e i bordi a denti di sega di marciapiedi e piazzali, sistemate le linee dipinte finite sull'erba o sui marciapiedi.
- Muri e guardrail: tolte tre barriere doppie, cime dei muri piu' regolari, una parte delle copertine riattaccata, teste dei guardrail che scendono a terra.
- Case: chiuse le fessure attorno a porte e finestre, 189 scale e rampe davanti a porte che restavano sospese, chiusi i colmi e gran parte dei buchi nei tetti, sistemati i comignoli, tolti quasi tutti gli sfarfallii.
- Vegetazione: erba, fiori, felci e sassi appoggiati al terreno vero. Tolti rami e foglie staccati, sagome tagliate e piante cresciute dentro case e muri. I fiori neri hanno di nuovo il loro colore.
- Terreno: tolte quasi tutte le punte, i denti e le pietre stirate, corretta la foto aerea nera accanto alla strada, rive e acqua dei torrenti riattaccate al terreno.
- Collisioni: seguono gli oggetti corretti. Le pareti invisibili sulle scarpate scendono con il terreno, quelle di tronchi e massi si spostano con loro e spariscono con gli alberi tolti. Le strisce pedonali 780 m dopo la stazione di Mesocco non sono piu' sbarrate dal guardrail.
- Erba 3D di Custom Shaders Patch anche sui prati lungo la A13 e fra le case.
- `strumenti/pulizia.zip`: script usati per la pulizia.

## v0.9.999

- Tre settori su ogni percorso. Alla fine di ogni settore e all'arrivo il tempo compare sullo schermo, con la differenza dal proprio migliore. I tempi migliori restano salvati per percorso e per auto (serve Custom Shaders Patch).

## v0.9.998

- Piazzale della stazione di Mesocco: asfalto rifatto, muri in cemento puliti, cordolo verso il prato, pavimento della pensilina.
- Hotlap e Practice partono 30 metri prima della linea, su tutti i percorsi.
- Portale di partenza con semaforo. In gara lo comanda il gioco; in Hotlap e Practice si accende quando l'auto e' ferma prima della linea (serve Custom Shaders Patch).
- Portale di arrivo con bandiere, festoni, balle di paglia, gomme e podio.
- L'uomo con il cartello "Pit" e' nascosto (serve Custom Shaders Patch). Al suo posto una ragazza in tuta da corsa anni 90 con la bandiera a scacchi.

## v0.9.995

- Facciate: tutte le skin prese da fotografie sono state ridisegnate da zero (168 pareti, stazione e chiese). Intonaci, pietre, zoccoli, cornici, insegne e crepe sono disegnati con i colori e le misure delle case vere.
- Finestre, porte, imposte e vetrine in rilievo anche sulle altre case fotografate, non solo su quelle entro 4 metri dalla strada.
- Aggiunti in 3D: scala della casa comunale, veranda e pensiline, balconi, tende, insegne, cassette di fiori, inferriate, portoni ad arco con rosta.
- `strumenti/generatore.zip`: script usati per creare la pista. `HANDOVER.md`: metodo per fare altri circuiti.

## v0.9.99

- Facciate in rilievo: 82 case entro 4 metri dalla strada hanno finestre incassate con vetri che riflettono, telai, davanzali, imposte aperte o chiuse, inferriate, porte e portoni con soglia, nelle posizioni e nei colori delle fotografie.
- Facciate con fotografie poco nitide: intonaco rifatto nel colore vero.
- Tetti: tolte le lingue sporgenti su alcune case di Mesocco.
- Sassi dei torrenti piu' leggeri.

## Vecchia v1.3.0

- Partenza sul piazzale della stazione di Mesocco e arrivo al distributore in fondo a San Bernardino; in discesa il contrario.
- Stazione, deposito, fermata dei bus e distributore ricostruiti uno per uno.
- Paesi: oltre 130 facciate prese da fotografie vere e messe sulle forme ufficiali delle case. Gli altri lati hanno intonaco e finestre della stessa casa.
- Tetti letti uno per uno sulle foto aeree a 10 cm: piode, ardesia, eternit, tegole e lamiera dove ci sono davvero.
- Torrenti con acqua, ciottoli e massi sotto i ponti di Mesocco e di San Bernardino e dove passano vicino alla strada.
- Recinzioni, siepi, muretti e segnaletica dei due paesi ricopiati da foto aeree e foto di strada; edera sui muri di sasso.
- Hotel Brocco e Posta con la sua terrazza, hotel Ravizza, albergo giallo con i balconi, posta, supermercati e ringhiere del ponte come nelle foto.
- Chiese costruite sulle misure prese dalle foto: rotonda e chiesa vecchia a San Bernardino, SS. Pietro e Paolo e San Rocco a Mesocco, piu' tre cappelle.
- Piante nuove: 17 alberi e 7 cespugli diversi in 3D, 4600 cespugli in piu' sulle scarpate, 215000 ciuffi di erba, fiori e felci.
- Muri: ogni disegno misura almeno 16 x 4 m. Asfalto con la grana dei sassi visibile da vicino.
- Marchi e loghi tolti dalle facciate.
- Modelli: si aggiungono `terreno.kn5`, `sassi.kn5`, `paesi.kn5`, `alberi_2d.kn5` ed `erba.kn5`. Prima di installare cancellare la vecchia cartella della pista.

## Vecchia v1.2.0

- Case: 628 edifici su 652 hanno forma, falde e altezze del modello 3D ufficiale swisstopo; le altre restano stimate.
- Facciate riprese da foto pubbliche per 40 edifici di San Bernardino e Mesocco (colori, imposte, balconi, abbaini); le altre sono stimate.
- Aggiunti 11 edifici che mancavano perche' toccano la strada, tra cui l'albergo Brocco e Posta.
- Finestre e porte seguono i piani veri anche sui pendii.
- `dati/case_schede.csv`: scheda di ogni edificio, con indicato cosa e' ufficiale, da foto o stimato.

## Vecchia v1.1.0

- Muri: disegno continuo di 62-93 m per ogni tipo di muro, punto di partenza diverso per ogni muro.
- Abitati: edifici tutti diversi (condomini, palazzi, chalet, case in pietra, stalle, garage), colore dei tetti dalla foto aerea, lampioni.
- Mesocco: ciottolato solo dove si vede nella foto aerea, posato lungo la strada, con cunette e file di lastre.
- Asfalti: taglio netto solo tra pezzi nuovi e vecchi, altrove passaggio graduale; crepe e rattoppi non si ripetono ogni 9 m.
- Modelli divisi in più file: `strada.kn5`, `muri.kn5`, `case.kn5` e `vegetazione_2.kn5` si aggiungono a quelli esistenti.

## Vecchia v1.0.0 (24 dicembre 2026)

- Prima versione: strada cantonale Mesocco - San Bernardino, 6 percorsi (3 in salita, 3 in discesa).
