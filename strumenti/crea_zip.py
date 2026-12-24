"""Controlla la pista e crea dist/mesocco_san_bernardino.zip.

Uso: python strumenti/crea_zip.py [--solo-controllo]
"""
import configparser
import json
import sys
import zipfile
from pathlib import Path

RADICE = Path(__file__).resolve().parent.parent
SORGENTE = RADICE / "pista"
NOME = "mesocco_san_bernardino"
PISTA = SORGENTE / NOME
ZIP = RADICE / "dist" / f"{NOME}.zip"


def controlla():
    errori = []
    file = sorted(p for p in SORGENTE.rglob("*") if p.is_file())

    for p in file:
        with p.open("rb") as f:
            if f.read(40).startswith(b"version https://git-lfs"):
                errori.append(f"{p.relative_to(RADICE)}: solo puntatore LFS, eseguire 'git lfs pull'")

    # models.ini = percorso principale, models_<nome>.ini = gli altri percorsi
    modelli = sorted(PISTA.glob("models*.ini"))
    if not (PISTA / "models.ini").is_file():
        errori.append("manca models.ini")
    for ini in modelli:
        cfg = configparser.ConfigParser()
        cfg.read(ini, encoding="utf-8")
        for sezione in cfg.sections():
            kn5 = cfg[sezione]["FILE"]
            if not (PISTA / kn5).is_file():
                errori.append(f"{ini.name}: manca {kn5}")

        nome = ini.stem.removeprefix("models").removeprefix("_")
        for rel in ("ai/fast_lane.ai", "ai/pit_lane.ai", "data/surfaces.ini", "data/map.ini", "map.png"):
            if not (PISTA / nome / rel).is_file():
                errori.append(f"percorso '{nome or 'principale'}': manca {rel}")
        ui = PISTA / "ui" / nome
        for rel in ("ui_track.json", "preview.png", "outline.png"):
            if not (ui / rel).is_file():
                errori.append(f"percorso '{nome or 'principale'}': manca ui/{rel}")
        if (ui / "ui_track.json").is_file():
            try:
                json.loads((ui / "ui_track.json").read_text(encoding="utf-8"))
            except ValueError as e:
                errori.append(f"{(ui / 'ui_track.json').relative_to(RADICE)}: {e}")

    if errori:
        sys.exit("ERRORI:\n  " + "\n  ".join(errori))
    print(f"Controllo superato: {len(modelli)} percorsi, {len(file)} file")
    return file


def main():
    file = controlla()
    if "--solo-controllo" in sys.argv[1:]:
        return
    ZIP.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(ZIP, "w", zipfile.ZIP_DEFLATED) as z:
        for p in file:
            z.write(p, p.relative_to(SORGENTE).as_posix())
    print(f"Creato {ZIP.relative_to(RADICE)} ({ZIP.stat().st_size / 1e6:.0f} MB)")


if __name__ == "__main__":
    main()
