"""Copies the current PC code into this Android project. Run it after you change anything in the PC app or the vendor tools:

    python sync_from_pc.py  [path-to-galaxy-trade]  [path-to-galaxy-vendor-tools]

Defaults assume the folders are next to this one:  ../galaxy-trade  and  ../galaxy-vendor-tools
"""
import shutil
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
trade = Path(sys.argv[1]) if len(sys.argv) > 1 else here.parent / "galaxy-trade"
vendor = Path(sys.argv[2]) if len(sys.argv) > 2 else here.parent / "galaxy-vendor-tools"
ign = shutil.ignore_patterns("__pycache__", "*.pyc")

if trade.exists():
    dst = here / "app/src/trade/python/app"
    shutil.rmtree(dst, ignore_errors=True)
    shutil.copytree(trade / "backend/app", dst, ignore=ign)
    fe = here / "app/src/trade/assets/frontend"
    shutil.rmtree(fe, ignore_errors=True)
    shutil.copytree(trade / "frontend", fe, ignore=ign)
    shutil.copy(trade / ".env.example", here / "app/src/trade/assets/env.example")
    print("PC app copied.")
else:
    print("galaxy-trade folder not found - skipped:", trade)
if vendor.exists():
    dst = here / "app/src/vendor/python"
    for f in ("keygen_core.py", "vendor_server.py", "vendor_page.py"):
        shutil.copy(vendor / f, dst / f)
    print("Vendor tools copied (the private key is NOT copied; paste it into the phone app once).")
else:
    print("galaxy-vendor-tools folder not found - skipped:", vendor)
