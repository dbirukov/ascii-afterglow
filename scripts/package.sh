#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

node --input-type=module -e '
    import { scenes, validate } from "./package/contents/ui/catalog.mjs";
    validate(scenes);
'

python3 - <<'PY'
import json
import re
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

package = Path("package")
metadata = package / "metadata.json"
version = json.loads(metadata.read_text())["KPlugin"]["Version"]
if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version):
    raise SystemExit("Expected a numeric major.minor.patch package version")

sources = [
    metadata,
    package / "contents/config/main.xml",
    *(package / "contents/ui").glob("*.qml"),
    *(package / "contents/ui").glob("*.mjs"),
    *(package / "contents/ui/scenes").glob("*.mjs"),
]
files = [(source.relative_to(package).as_posix(), source) for source in sources]
files.append(("LICENSE", Path("LICENSE")))
for _, source in files:
    if source.is_symlink() or not source.is_file():
        raise SystemExit(f"Expected a regular file: {source}")

dist = Path("dist")
dist.mkdir(exist_ok=True)
output = dist / f"ascii-afterglow-{version}.zip"
with ZipFile(output, "w", compression=ZIP_DEFLATED) as archive:
    for name, source in sorted(files):
        entry = ZipInfo(name)
        entry.create_system = 3
        entry.external_attr = 0o100644 << 16
        archive.writestr(entry, source.read_bytes(), compress_type=ZIP_DEFLATED)
print(output)
PY
