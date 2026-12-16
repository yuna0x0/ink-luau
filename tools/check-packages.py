"""Build and inspect the release archives without publishing. Requires Python 3.11+."""

import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile
import tomllib
import zipfile


def run(*args, cwd=None):
    subprocess.run(args, cwd=cwd, check=True)


def require(valid, message):
    if not valid:
        raise SystemExit(message)


def read_package(path):
    files = {}
    if path.suffix == ".zip":
        with zipfile.ZipFile(path) as archive:
            for entry in archive.infolist():
                if not entry.is_dir():
                    require(entry.filename not in files, f"Duplicate {entry.filename}")
                    files[entry.filename] = archive.read(entry)
    else:
        with tarfile.open(path) as archive:
            for entry in archive:
                if entry.isdir():
                    continue
                name = entry.name.removeprefix("./")
                if path.suffix == ".tgz":
                    require(name.startswith("package/"), name)
                    name = name.removeprefix("package/")
                require(entry.isfile() and name not in files, f"Unexpected entry {name}")
                files[name] = archive.extractfile(entry).read()
    return files


def check(path, manifest, extra=()):
    files = read_package(path)
    expected = common | {name: Path(name).read_bytes() for name in extra}
    diff = files.keys() ^ (expected.keys() | {manifest})
    require(not diff, f"{path}: unexpected or missing files {sorted(diff)}")
    for name, data in expected.items():
        # Wally serializes the Rojo project with its own indentation.
        if name == "default.project.json":
            require(json.loads(files[name]) == json.loads(data), f"{path}: changed Rojo project")
        else:
            require(files[name] == data, f"{path}: content mismatch in {name}")
    print(f"Verified {len(files)} files in {path}")
    return files[manifest].decode()


package = json.loads(Path("package.json").read_text())
version = package["version"]
name = "yuna0x0/ink"
require(package["name"] == "@yuna0x0/ink-luau" and package["main"] == "src/init.luau"
        and package["types"] == "index.d.ts", "Check npm name and entry points")
common = {p.as_posix(): p.read_bytes() for p in Path("src").rglob("*.luau")}
require("src/init.luau" in common, "Run from the repository root")
for notice in ("README.md", "LICENSE", "THIRD-PARTY-NOTICES.md"):
    common[notice] = Path(notice).read_bytes()

Path("build").mkdir(exist_ok=True)
out = Path(tempfile.mkdtemp(prefix="packages-", dir="build")).resolve()
run("wally", "package", "--output", out / "ink.zip")
wally = tomllib.loads(check(out / "ink.zip", "wally.toml", ["default.project.json"]))["package"]
require((wally["name"], wally["version"], wally["realm"]) == (name, version, "shared"),
        "Check the Wally package name, version and realm")

for target in ("luau", "roblox"):
    folder = out / f"pesde-{target}"
    for filename in common:
        dest = folder / filename
        dest.parent.mkdir(exist_ok=True, parents=True)
        shutil.copyfile(filename, dest)
    manifest = Path("pesde.toml").read_text()
    expected = {"environment": target, "lib": "src/init.luau"}
    if target == "roblox":
        expected["build_files"] = ["src"]
        manifest = manifest.replace('environment = "luau"', 'environment = "roblox"\nbuild_files = ["src"]', 1)
    (folder / "pesde.toml").write_text(manifest)
    run("pesde", "install", cwd=folder)
    run("pesde", "publish", "--dry-run", cwd=folder)
    data = tomllib.loads(check(folder / "package.tar.gz", "pesde.toml"))
    require((data["name"], data["version"], data["target"]) == (name, version, expected),
            f"Check the pesde {target} package name, version and target")

tarball = out / "ink.tgz"
run("pnpm", "pack", "--out", tarball)
npm = json.loads(check(tarball, "package.json", ["index.d.ts"]))
for key in ("name", "version", "main", "types", "license", "repository"):
    require(npm[key] == package[key], f"Check npm {key}")
run("pnpm", "stage", "publish", tarball, "--dry-run", "--no-git-checks", "--ignore-scripts", "--access", "public")
digest = hashlib.sha256(tarball.read_bytes()).hexdigest()
if os.getenv("GITHUB_OUTPUT"):
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        print(f"npm_sha256={digest}", file=output)
print(f"npm SHA-256: {digest}")
print(f"Checked v{version} in {out}")
