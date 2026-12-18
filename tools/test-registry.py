"""Build a local consumer before the new versions exist on the registries."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import zipfile

out = Path(sys.argv[1]).resolve()
version = json.loads(Path('package.json').read_text())['version']
game = out / 'pesde/game'
consumer = out / 'consumer'
consumer.mkdir()
# Model Wally's generated aliases with the actual packaged Rojo trees.
for kind, name, alias, directory in [
    ("ink", "ink", "ink", "shared"),
    ("roblox", "ink-roblox", "InkRoblox", "shared"),
    ("debugger", "ink-debugger", "InkDebugger", "server"),
]:
    root = consumer / directory
    index = f"yuna0x0_{name}@{version}"
    entry = root / "_Index" / index
    with zipfile.ZipFile(out / (kind + ".zip")) as archive:
        archive.extractall(entry / name)
    (root / (alias + ".luau")).write_text(f'return require(script.Parent._Index["{index}"]["{name}"])\n')
    if kind == "roblox":
        (entry / "ink.luau").write_text(f'return require(script.Parent.Parent["yuna0x0_ink@{version}"].ink)\n')

# Use the aliases written by pesde and materialize workspace symlinks for Rojo.
for key in ("roblox_packages", "roblox_server_packages"):
    shutil.copytree(game / key, consumer / key, ignore=shutil.ignore_patterns("*.tar.gz", "*.lock"))
shutil.copytree("place", consumer / "place")
shutil.copytree("tests/registry", consumer / "scripts")
project = {
    "name": "Registry consumer",
    "tree": {
        "$path": "place",
        "ReplicatedStorage": {"Pesde": {"$path": "roblox_packages"}, "Wally": {"$path": "shared"}},
        "ServerScriptService": {"Pesde": {"$path": "roblox_server_packages"}, "Wally": {"$path": "server"},
                                "Check": {"$path": "scripts/Server.server.luau"}},
        "StarterPlayer": {"$path": "place/starterplayer.project.json", "StarterPlayerScripts": {
            "$className": "StarterPlayerScripts", "Check": {"$path": "scripts/Client.client.luau"}}}
    },
}
(consumer / "default.project.json").write_text(json.dumps(project))
subprocess.run(["rojo", "build", consumer, "-o", out / "InkRegistry.rbxl"], check=True)
cli = out / "pesde/tools/cli/src/main.luau"
subprocess.run(["lune", "run", cli, "compile", "-o", out / "ferry.json", "example/ferry.ink"], check=True)
subprocess.run(["lune", "run", cli, "strings", out / "ferry.json", out / "strings.csv"], check=True)
subprocess.run([sys.executable, "tools/check-demo.py", out / "strings.csv"], check=True)
