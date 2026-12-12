from pathlib import Path
import re
import sys

output = Path(sys.argv[1])
output.mkdir(parents=True, exist_ok=True)
stale = set(output.glob("*.desktop"))

for row in Path(__file__).with_name("apps.tsv").read_text().splitlines():
    if not row or row.startswith("#"):
        continue
    label, app, keywords = row.split("\t")
    source = Path("/usr/share/applications") / (app + ".desktop")
    if not source.exists():
        continue
    target = output / source.name
    stale.discard(target)
    entry, *actions = source.read_text().split("[Desktop Action ")
    name = re.search(r"^Name=(.*)$", entry, re.M)[1]
    title = label if label == name else f"{label} ({name})"
    entry = re.sub(r"^Name\[[^]]+\]=.*\n", "", entry, flags=re.M)
    entry = re.sub(r"^Name=.*$", lambda _: "Name=" + title, entry, count=1, flags=re.M)
    entry = re.sub(r"^Keywords(?:\[[^]]+\])?=", lambda m: m[0] + keywords + ";", entry, flags=re.M)
    if "\nKeywords=" not in entry:
        entry = entry.replace("[Desktop Entry]", f"[Desktop Entry]\nKeywords={keywords};")
    text = "[Desktop Action ".join([entry, *actions])
    if not target.exists() or target.read_text() != text:
        target.write_text(text)

for path in stale:
    path.unlink()
