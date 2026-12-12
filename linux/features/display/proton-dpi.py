from pathlib import Path
import shutil
import subprocess
import tempfile

if subprocess.run(["pgrep", "-x", "wineserver"], stdout=subprocess.DEVNULL).returncode == 0:
    raise SystemExit("Close Wine and Proton apps first.")

root = Path.home() / ".steam/root/steamapps/compatdata"
backup = None
for registry in root.glob("*/pfx/user.reg"):
    data = registry.read_bytes()
    start = data.index(rb"[Control Panel\\Desktop]")
    end = data.index(b"\n\n", start)
    if b'"LogPixels"=' in data[start:end]:
        continue

    if backup is None:
        backup = Path(tempfile.mkdtemp(prefix="proton-dpi-"))
        print("Backups:", backup)
    app = registry.parents[1].name
    shutil.copy2(registry, backup / f"{app}.reg")
    temp = registry.with_suffix(".reg.new")
    with temp.open("xb") as file:
        file.write(data[:end] + b'\n"LogPixels"=dword:000000c0' + data[end:])
    shutil.copymode(registry, temp)
    temp.replace(registry)
    print(app, "192 DPI")
