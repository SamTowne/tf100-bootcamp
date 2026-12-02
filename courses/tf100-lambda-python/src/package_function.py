#!/usr/bin/env python3
import sys
import zipfile
from pathlib import Path


SOURCE = Path(__file__).resolve().parent
OUTPUT = SOURCE.parent / "dist" / "function.zip"


def main() -> int:
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(OUTPUT, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        source = SOURCE / "handler.py"
        info = zipfile.ZipInfo("handler.py", date_time=(1980, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o100755 << 16
        archive.writestr(info, source.read_bytes())
    print(OUTPUT)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
