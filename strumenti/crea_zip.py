"""Controlla i circuiti e crea dist/mesocco_san_bernardino.zip.

Uso: python strumenti/crea_zip.py [--solo-controllo]

Ogni cartella di pista/ e' un circuito con salita (principale) e discesa. I modelli grandi stanno solo
in mesocco_san_bernardino: gli altri circuiti li leggono da li' (FILE=../mesocco_san_bernardino/...).
"""
import configparser
import json
import sys
import zipfile
from pathlib import Path

RADICE = Path(__file__).resolve().parent.parent
SORGENTE = RADICE / "pista"
ZIP = RADICE / "dist" / "mesocco_san_bernardino.zip"
CIRCUITI = ("mesocco_san_bernardino", "mesocco_pian_san_giacomo", "pian_san_giacomo_san_bernardino")
LIMITE_GITHUB = 2 * 1024**3  # un file allegato a una Release deve restare sotto i 2 GB


def controlla_circuito(pista, usati):
    errori = []
    # models.ini = salita, models_<nome>.ini = gli altri percorsi
    modelli = sorted(pista.glob("models*.ini"))
    if not (pista / "models.ini").is_file():
        errori.append(f"{pista.name}: manca models.ini")
    for ini in modelli:
        nome = ini.stem.removeprefix("models").removeprefix("_")
        dove = f"{pista.name}/{nome or 'principale'}"
        cfg = configparser.ConfigParser()
        cfg.read(ini, encoding="utf-8")
        for n, sezione in enumerate(cfg.sections()):
            if sezione != f"MODEL_{n}":  # il gioco si ferma al primo numero che manca
                errori.append(f"{dove}: {sezione} al posto di MODEL_{n}")
            kn5 = (pista / cfg[sezione]["FILE"]).resolve()
            if SORGENTE.resolve() not in kn5.parents or not kn5.is_file():
                errori.append(f"{dove}: manca {cfg[sezione]['FILE']}")
            usati.add(kn5)

        for rel in ("ai/fast_lane.ai", "ai/pit_lane.ai", "data/surfaces.ini", "data/map.ini", "map.png"):
            if not (pista / nome / rel).is_file():
                errori.append(f"{dove}: manca {rel}")
        ui = pista / "ui" / nome
        for rel in ("ui_track.json", "preview.png", "outline.png"):
            if not (ui / rel).is_file():
                errori.append(f"{dove}: manca ui/{rel}")
        if (ui / "ui_track.json").is_file():
            try:
                scheda = json.loads((ui / "ui_track.json").read_text(encoding="utf-8"))
                if not scheda["name"].endswith(("Uphill", "Downhill")):
                    errori.append(f"{dove}: il nome non dice Uphill o Downhill")
            except (ValueError, KeyError) as e:
                errori.append(f"{dove}: ui_track.json: {e!r}")
    return errori, len(modelli)


def controlla():
    errori, percorsi, usati = [], 0, set()
    file = sorted(p for p in SORGENTE.rglob("*") if p.is_file())

    for p in file:
        with p.open("rb") as f:
            if f.read(40).startswith(b"version https://git-lfs"):
                errori.append(f"{p.relative_to(RADICE)}: solo puntatore LFS, eseguire 'git lfs pull'")

    cartelle = {p.name for p in SORGENTE.iterdir() if p.is_dir()}
    if cartelle != set(CIRCUITI):
        errori.append(f"cartelle in pista/: {sorted(cartelle)}, attese {sorted(CIRCUITI)}")
    for nome in CIRCUITI:
        e, n = controlla_circuito(SORGENTE / nome, usati)
        errori += e
        percorsi += n

    # i kn5 di extension/ li carica Custom Shaders Patch, non i models.ini
    for p in file:
        if p.suffix == ".kn5" and "extension" not in p.parts and p.resolve() not in usati:
            errori.append(f"{p.relative_to(RADICE)}: nessun percorso lo carica")

    if errori:
        sys.exit("ERRORI:\n  " + "\n  ".join(errori))
    print(f"Controllo superato: {len(CIRCUITI)} circuiti, {percorsi} percorsi, {len(file)} file")
    return file


def main():
    file = controlla()
    if "--solo-controllo" in sys.argv[1:]:
        return
    ZIP.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(ZIP, "w", zipfile.ZIP_DEFLATED) as z:
        for p in file:
            z.write(p, p.relative_to(SORGENTE).as_posix())
    peso = ZIP.stat().st_size
    print(f"Creato {ZIP.relative_to(RADICE)} ({peso / 1e6:.0f} MB)")
    if peso >= LIMITE_GITHUB:
        sys.exit("ERRORE: lo zip supera i 2 GB, GitHub non lo accetta in una Release")


if __name__ == "__main__":
    main()
