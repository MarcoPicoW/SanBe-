# Versioni

## v1.2.0

- Case: 628 edifici su 652 hanno forma, falde e altezze del modello 3D ufficiale swisstopo; le altre restano stimate.
- Facciate riprese da foto pubbliche per 40 edifici di San Bernardino e Mesocco (colori, imposte, balconi, abbaini); le altre sono stimate.
- Aggiunti 11 edifici che mancavano perche' toccano la strada, tra cui l'albergo Brocco e Posta.
- Finestre e porte seguono i piani veri anche sui pendii.
- `dati/case_schede.csv`: scheda di ogni edificio, con indicato cosa e' ufficiale, da foto o stimato.

## v1.1.0

- Muri: disegno continuo di 62-93 m per ogni tipo di muro, punto di partenza diverso per ogni muro.
- Abitati: edifici tutti diversi (condomini, palazzi, chalet, case in pietra, stalle, garage), colore dei tetti dalla foto aerea, lampioni.
- Mesocco: ciottolato solo dove si vede nella foto aerea, posato lungo la strada, con cunette e file di lastre.
- Asfalti: taglio netto solo tra pezzi nuovi e vecchi, altrove passaggio graduale; crepe e rattoppi non si ripetono ogni 9 m.
- Modelli divisi in più file: `strada.kn5`, `muri.kn5`, `case.kn5` e `vegetazione_2.kn5` si aggiungono a quelli esistenti.

## v1.0.0

- Prima versione: strada cantonale Mesocco - San Bernardino, 6 percorsi (3 in salita, 3 in discesa).
