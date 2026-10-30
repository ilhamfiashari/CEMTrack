"""Cek komponen yang sudah/akan habis masa dukungnya (EOL) lewat endoflife.date.

Versi dibaca dari file repo (bukan ditulis ulang di sini) supaya tidak melenceng:
image Docker, compose, Python AI service, dan Node di CI. Keluar dengan kode 1
jika ada komponen yang SUDAH EOL; yang akan EOL dalam WARN_DAYS hari hanya diberi
peringatan.
"""
import datetime
import json
import re
import sys
import urllib.request

WARN_DAYS = 240


def read(path):
    with open(path, encoding="utf-8") as handle:
        return handle.read()


def cycle(path, pattern):
    match = re.search(pattern, read(path), re.M)
    if not match:
        sys.exit(f"Versi tidak ditemukan di {path} (pola: {pattern})")
    return match.group(1)


# (nama tampil, produk endoflife.date, versi/siklus, sumber)
COMPONENTS = [
    ("PHP (image produksi)", "php",
     ".".join(cycle("backend/Dockerfile.prod", r"^FROM php:(\d+\.\d+)").split(".")[:2]),
     "backend/Dockerfile.prod"),
    ("MariaDB (database produksi)", "mariadb",
     cycle("docker-compose.prod.yml", r"image: mariadb:(\d+\.\d+)"),
     "docker-compose.prod.yml"),
    ("nginx (reverse proxy)", "nginx",
     cycle("docker-compose.prod.yml", r"nginx-unprivileged:(\d+\.\d+)"),
     "docker-compose.prod.yml"),
    ("Python (AI service)", "python",
     cycle("ai-service/Dockerfile", r"^FROM python:(\d+\.\d+)"),
     "ai-service/Dockerfile"),
    ("Node.js (build frontend backend)", "nodejs",
     cycle(".github/workflows/ci.yml", r"node-version:\s*(\d+)"),
     ".github/workflows/ci.yml"),
]


def fetch(product):
    request = urllib.request.Request(
        f"https://endoflife.date/api/{product}.json",
        headers={"User-Agent": "cemtrack-ci"},
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)


def main():
    today = datetime.date.today()
    expired = 0
    for name, product, wanted, source in COMPONENTS:
        entry = next((c for c in fetch(product) if str(c["cycle"]) == wanted), None)
        if entry is None:
            print(f"?? {name} {wanted}: siklus tidak dikenal endoflife.date ({source})")
            continue
        eol = entry["eol"]
        if eol is False:
            print(f"OK  {name} {wanted}: masih didukung tanpa tanggal EOL")
            continue
        end = datetime.date.fromisoformat(eol) if isinstance(eol, str) else None
        if end is None or end <= today:
            expired += 1
            print(f"EOL {name} {wanted}: SUDAH EOL ({eol}) -> naikkan versi di {source}")
            print(f"::error file={source}::{name} {wanted} sudah EOL ({eol})")
            continue
        days = (end - today).days
        if days <= WARN_DAYS:
            print(f"!!  {name} {wanted}: EOL {end} ({days} hari lagi) -> rencanakan upgrade ({source})")
            print(f"::warning file={source}::{name} {wanted} EOL {end} ({days} hari lagi)")
        else:
            print(f"OK  {name} {wanted}: EOL {end} ({days} hari lagi)")
    sys.exit(1 if expired else 0)


if __name__ == "__main__":
    main()
