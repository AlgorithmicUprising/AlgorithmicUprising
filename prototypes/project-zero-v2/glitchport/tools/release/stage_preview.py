"""Create a new local candidate from a legacy site root and a verified Glitchport export."""
import argparse
import shutil
from pathlib import Path

parser = argparse.ArgumentParser()
for name in ("legacy_site", "preview_export", "candidate"):
    parser.add_argument(name, type=Path)
args = parser.parse_args()
for source_dir in (args.legacy_site, args.preview_export):
    if args.candidate.resolve().is_relative_to(source_dir.resolve()):
        parser.error("Place the candidate outside both input directories")
legacy = args.legacy_site / "open-world/index.html"
html = legacy.read_text()
if html.count("</body>") != 1 or (legacy.parent / "glitchport").exists():
    parser.error("Expected an unmodified legacy shell without a preview")
source = args.preview_export
game = (source / "index.html").read_text()
config = "new Engine(GODOT_CONFIG)"
if game.count(config) != 1:
    parser.error("Unrecognized Godot export")
if not args.legacy_site.is_dir() or args.candidate.exists():
    parser.error("Select a fresh candidate directory")
shutil.copytree(args.legacy_site, args.candidate)
root = args.candidate / "open-world"
preview = root / "glitchport"
shutil.copytree(source, preview / "game")
# Free skate has no persistence. Do not mount the campaign's IndexedDB filesystem.
(preview / "game/index.html").write_text(game.replace(config, "new Engine({...GODOT_CONFIG, persistentPaths: []})"))
shutil.copyfile(Path(__file__).with_name("preview.html"), preview / "index.html")
link = '<a href="./glitchport/" style="position:fixed;bottom:0;right:0;z-index:10;background:#151620;color:white;padding:.45em">Glitchport free-skate preview</a>'
(root / "index.html").write_text(html.replace("</body>", link + "\n</body>"))
