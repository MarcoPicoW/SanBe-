"""Controlla i circuiti della strada Rossa - Hinterrhein e crea dist/rossa_hinterrhein.zip.

Uso: python strumenti/crea_zip_rossa.py CARTELLA [--pezzi CARTELLA_PEZZI]

CARTELLA contiene i cinque circuiti e i due file di istruzioni. I modelli grandi (2,3 GB) non stanno nel
repo: lo zip si crea sul PC e si allega alla Release. Con --pezzi lo zip viene anche diviso in parti da
90 MB con l'elenco SHA-256: servono per consegnarlo a GitHub con git (vedi .github/workflows/release.yml).
"""
import hashlib
import sys
import zipfile
from pathlib import Path

import crea_zip as base

CIRCUITI = ("rossa_hinterrhein", "grono_rossa", "grono_passo_san_bernardino", "mesocco_hinterrhein", "san_bernardino_hinterrhein")
ZIP = base.RADICE / "dist" / "rossa_hinterrhein.zip"
PEZZO = 90 * 1024**2


def controlla(sorgente):
    base.SORGENTE = sorgente
    errori, percorsi, usati = [], 0, set()
    cartelle = {p.name for p in sorgente.iterdir() if p.is_dir()}
    if cartelle != set(CIRCUITI):
        errori.append(f"cartelle: {sorted(cartelle)}, attese {sorted(CIRCUITI)}")
    for nome in CIRCUITI:
        e, n = base.controlla_circuito(sorgente / nome, usati)
        errori += [x for x in e if "Uphill o Downhill" not in x]  # qui i nomi dicono anche "Reverse"
        percorsi += n
    file = sorted(p for p in sorgente.rglob("*") if p.is_file())
    for p in file:
        if p.suffix == ".kn5" and "extension" not in p.parts and p.resolve() not in usati:
            errori.append(f"{p.relative_to(sorgente)}: nessun percorso lo carica")
    for rel in ("LEGGIMI.txt", "README.txt"):
        if not (sorgente / rel).is_file():
            errori.append(f"manca {rel}")
    if errori:
        sys.exit("ERRORI:\n  " + "\n  ".join(errori))
    print(f"Controllo superato: {len(CIRCUITI)} circuiti, {percorsi} percorsi, {len(file)} file")
    return file


def main():
    sorgente = Path(sys.argv[1]).resolve()
    file = controlla(sorgente)
    ZIP.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(ZIP, "w", zipfile.ZIP_DEFLATED) as z:
        for p in file:
            z.write(p, p.relative_to(sorgente).as_posix())
    peso = ZIP.stat().st_size
    print(f"Creato {ZIP.name} ({peso / 1e6:.0f} MB)")
    if peso >= base.LIMITE_GITHUB:
        sys.exit("ERRORE: lo zip supera i 2 GB, GitHub non lo accetta in una Release")
    if "--pezzi" in sys.argv:
        dove = Path(sys.argv[sys.argv.index("--pezzi") + 1])
        dove.mkdir(parents=True, exist_ok=True)
        tutto, n = hashlib.sha256(), 0
        with ZIP.open("rb") as f:
            while dati := f.read(PEZZO):
                tutto.update(dati)
                (dove / f"rossa_hinterrhein.zip.{n:03d}").write_bytes(dati)
                n += 1
        (dove / "rossa_hinterrhein.zip.sha256").write_text(f"{tutto.hexdigest()}  rossa_hinterrhein.zip\n", newline="\n")
        print(f"{n} pezzi, sha256 {tutto.hexdigest()}")


if __name__ == "__main__":
    main()
