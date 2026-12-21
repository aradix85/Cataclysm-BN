"""Registry mods in the user mods folder: those a release bundles and those the owner added.

    python build-scripts/bn_access_mods.py                  says which are missing or behind
    python build-scripts/bn_access_mods.py --update         installs those
    python build-scripts/bn_access_mods.py --update ID ...  the same, and adds these registry ids

The release bundles `data/mods/external.json` into `data/mods`; a local build does not, so they
go into `mods/` here, and a sound pack into `sound/`, unpacked the way `bundle-registry-mods.ts`
does. `config/registry_mods.json` holds the installed version of each.
"""
import argparse
import io
import json
import shutil
import sys
import tempfile
import urllib.request
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
REGISTRY = "https://mods.cataclysmbn.org/generated/mods.json"
BUNDLED = REPO / "data" / "mods" / "external.json"
RECORD = REPO / "config" / "registry_mods.json"
# Where each package type goes, and the file that marks its folder.
KINDS = {"mod": (REPO / "mods", "modinfo.json*"), "soundpack": (REPO / "sound", "soundpack.*")}


def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": "bn-access-mods"})
    with urllib.request.urlopen(request) as response:
        return response.read()


def install(source, kind):
    home, marker = KINDS[kind]
    with tempfile.TemporaryDirectory() as temp:
        zipfile.ZipFile(io.BytesIO(fetch(source["url"]))).extractall(temp)
        root = Path(temp)
        if source.get("extract_path"):
            parts = Path(source["extract_path"]).parts
            found = [p for p in root.rglob("*") if p.is_dir() and p.parts[-len(parts):] == parts]
        else:
            found = [p for p in root.iterdir() if p.is_dir()]
        if len(found) != 1 or not list(found[0].glob(marker)):
            sys.exit(f"{source['url']} holds no single {kind} folder")
        target = home / found[0].name
        shutil.rmtree(target, ignore_errors=True)
        shutil.copytree(found[0], target)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--update", action="store_true")
    parser.add_argument("ids", nargs="*")
    args = parser.parse_args()

    registry = {entry["id"]: entry for entry in json.loads(fetch(REGISTRY))}
    bundled = {entry["id"]: entry for entry in json.loads(BUNDLED.read_text(encoding="utf-8"))}
    record = json.loads(RECORD.read_text(encoding="utf-8")) if RECORD.exists() else {}
    for mod in args.ids:
        record.setdefault(mod, None)

    for mod in sorted({*bundled, *record}):
        entry = registry[mod]
        have, latest = record.get(mod), entry["version"]
        if have == latest:
            continue
        print(f"{mod}: {have or 'missing'}, registry {latest}")
        if args.update:
            install({**entry["source"], **bundled.get(mod, {})}, entry.get("package_type", "mod"))
            record[mod] = latest
            RECORD.write_text(json.dumps(record, indent=2, sort_keys=True) + "\n", encoding="utf-8")


main()
