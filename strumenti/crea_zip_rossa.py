"""Controlla i circuiti della strada Rossa - Hinterrhein e crea dist/rossa_hinterrhein.zip.

Uso: python strumenti/crea_zip_rossa.py CARTELLA [--solo-controllo] [--pezzi CARTELLA_PEZZI]

CARTELLA contiene i cinque circuiti e i due file di istruzioni. I modelli grandi (circa 3 GB) non stanno nel
repo: lo zip si crea sul PC e si allega alla Release. Con --pezzi lo zip viene anche diviso in parti da
90 MB con l'elenco SHA-256: servono per consegnarlo a GitHub con git (vedi .github/workflows/release.yml).
Nello zip entra anche l'app delle foto ricordo (app/sb90_photos), sotto apps/lua/.
"""
import configparser
import hashlib
import json
import sys
import zipfile
from pathlib import Path

RADICE = Path(__file__).resolve().parent.parent
CIRCUITI = ("rossa_hinterrhein", "grono_rossa", "grono_passo_san_bernardino", "mesocco_hinterrhein", "san_bernardino_hinterrhein")
APP = RADICE / "app" / "sb90_photos"
ZIP = RADICE / "dist" / "rossa_hinterrhein.zip"
PEZZO = 90 * 1024**2
LIMITE_GITHUB = 2 * 1024**3  # un file allegato a una Release deve restare sotto i 2 GB


def controlla_circuito(pista, sorgente, usati):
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
            if sorgente not in kn5.parents or not kn5.is_file():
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
                json.loads((ui / "ui_track.json").read_text(encoding="utf-8"))["name"]
            except (ValueError, KeyError) as e:
                errori.append(f"{dove}: ui_track.json: {e!r}")
    return errori, len(modelli)


def controlla(sorgente):
    errori, percorsi, usati = [], 0, set()
    cartelle = {p.name for p in sorgente.iterdir() if p.is_dir()}
    if cartelle != set(CIRCUITI):
        errori.append(f"cartelle: {sorted(cartelle)}, attese {sorted(CIRCUITI)}")
    for nome in CIRCUITI:
        e, n = controlla_circuito(sorgente / nome, sorgente, usati)
        errori += e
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


def controlla_app(app):
    manifesto = configparser.ConfigParser()
    manifesto.read(app / "manifest.ini", encoding="utf-8")
    if "ABOUT" not in manifesto or not (app / f"{app.name}.lua").is_file():
        sys.exit(f"ERRORI:\n  app {app.name}: manca manifest.ini o {app.name}.lua")
    return sorted(p for p in app.rglob("*") if p.is_file())


def main():
    sorgente = Path(sys.argv[1]).resolve()
    file = [(p, p.relative_to(sorgente).as_posix()) for p in controlla(sorgente)]
    file += [(p, f"apps/lua/{APP.name}/{p.relative_to(APP).as_posix()}") for p in controlla_app(APP)]
    if "--solo-controllo" in sys.argv:
        return
    ZIP.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(ZIP, "w", zipfile.ZIP_DEFLATED) as z:
        for p, nome in file:
            z.write(p, nome)
    peso = ZIP.stat().st_size
    print(f"Creato {ZIP.name} ({peso / 1e6:.0f} MB)")
    if peso >= LIMITE_GITHUB:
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
