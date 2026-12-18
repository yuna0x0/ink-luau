"""Build and inspect the release archives without publishing. Requires Python 3.11+."""

import argparse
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


def check(path, folder, manifest, kind):
    files = read_package(path)
    expected = {p.relative_to(folder).as_posix(): p for p in (folder / "src").rglob("*") if p.is_file()}
    for name in ["LICENSE", "THIRD-PARTY-NOTICES.md", "README.md"]:
        expected[name] = folder / name
    if path.suffix == ".tgz":
        expected["index.d.ts"] = folder / "index.d.ts"
    if path.suffix == ".zip":
        expected["default.project.json"] = folder / "default.project.json"
    diff = files.keys() ^ (expected.keys() | {manifest})
    require(not diff, f"{path}: unexpected or missing files {sorted(diff)}")
    for name, source in expected.items():
        if name == "default.project.json":
            require(json.loads(files[name]) == json.loads(source.read_bytes()), "Changed Rojo project")
        else:
            require(files[name] == source.read_bytes(), f"{path}: content mismatch in {name}")
    if manifest == "package.json":
        data = json.loads(files[manifest])
        original = json.loads((folder / manifest).read_bytes())
        require(data == original, f"Changed npm manifest in {path}")
        require(data["main"] in files and data["types"] in files, "Missing entry point")
        require("scripts" not in data and not data.get("private"), "Unexpected npm lifecycle or scope")
        require(data["publishConfig"] == {"access": "public"}, "Unexpected npm publish settings")
        require(data["repository"] == {
            "type": "git",
            "url": "git+https://github.com/yuna0x0/ink-luau.git",
            "directory": f"modules/{kind}",
        }, "Check npm provenance repository")
        require(len(set(data["keywords"])) == len(data["keywords"]), "Duplicate npm keywords")
        deps = {"@yuna0x0/ink-luau": version} if kind == "roblox" else {}
        peers = {"@yuna0x0/ink-roblox": version} if kind == "debugger" else {}
        require(data.get("dependencies", {}) == deps and data.get("peerDependencies", {}) == peers,
                f"Wrong npm dependencies for {kind}")
        require(not any(data.get(key) for key in (
            "optionalDependencies", "devDependencies", "bundledDependencies", "bundleDependencies", "peerDependenciesMeta"
        )), "Unexpected npm dependency settings")
        name = "@yuna0x0/" + npm_names[kind]
    elif manifest == "wally.toml":
        doc = tomllib.loads(files[manifest].decode())
        data = doc["package"]
        name = "yuna0x0/" + names[kind]
        require(data["realm"] == ("server" if kind == "debugger" else "shared"), "Wrong realm")
        if kind == "roblox":
            require(doc["dependencies"]["ink"] == "yuna0x0/ink@=" + version, "Wrong Wally dependency")
    else:
        data = tomllib.loads(files[manifest].decode())
        name = "yuna0x0/" + names[kind].replace("-", "_")
        target = data["target"]
        env = {"debugger": "roblox_server", "cli": "lune"}.get(kind, "luau" if folder.parent.name == "tools" else "roblox")
        require(target["environment"] == env, f"Expected {env}")
        require(target.get("lib", target.get("bin")) == ("src/main.luau" if kind == "cli" else "src/init.luau"), "Wrong entry point")
        if env.startswith("roblox"):
            require(target["build_files"] == ["src"], "Wrong build files")
        if kind in ("cli", "roblox"):
            dep = data["dependencies"]["ink"]
            require((dep["name"], dep["version"], dep["target"]) ==
                    ("yuna0x0/ink", "=" + version, "luau" if kind == "cli" else "roblox"), "Wrong pesde dependency")
    require((data["name"], data["version"], data["license"]) == (name, version, "MIT"), f"Check {name}")
    author = workspace["author"]
    require(data.get("authors", [data.get("author")]) == [author], f"Check {name} author")
    print(f"Verified {name} ({len(files)} files) in {path}")


def write_json(file, data):
    file.write_text(json.dumps(data, indent=2) + "\n")


def stage(parent, kind, registry):
    module = Path("modules") / kind
    folder = parent / kind
    src = folder / "src"
    src.mkdir(parents=True)
    for file in ("LICENSE", "THIRD-PARTY-NOTICES.md"):
        shutil.copyfile(file, folder / file)
    shutil.copyfile(module / "README.md", folder / "README.md")
    for file in (module / "src").rglob("*.luau"):
        dest = src / file.relative_to(module / "src")
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(file, dest)
    if kind == "cli":
        (src / "core").mkdir()
        for lib in ("Strings", "Tags"):
            shutil.copyfile(Path("modules/roblox/src/core") / (lib + ".luau"), src / "core" / (lib + ".luau"))
        adapter = src / "dependencies.luau"
        adapter.write_text(adapter.read_text().replace("../../ink/src", "../luau_packages/ink")
                           .replace("../../roblox/src/core/Strings", "./core/Strings"))
    else:
        project = json.loads(Path(projects[kind] + ".project.json").read_text())
        attrs = project["tree"]["$attributes"]
        require(attrs["InkVersion"] == version, "Version mismatch in " + kind)
        attrs["InkExternal"] = True
        write_json(src / "init.meta.json", {"attributes": attrs})
        if kind == "debugger":
            (src / "InkDebugger.luau").rename(src / "init.luau")
            panel = project["tree"]["Panel"]
            write_json(src / "Panel.meta.json", {"properties": panel["$properties"], "attributes": panel["$attributes"]})
        if kind == "roblox":
            entry = module / "entry.luau"
            shutil.copyfile(entry, src / "init.luau")
            imports = {"npm": 'script.Parent.Parent.Parent["ink-luau"].src',
                       "wally": "script.Parent.Parent.ink",
                       "pesde": "script.Parent.Parent.roblox_packages.ink"}
            header = entry.read_text().split("]]", 1)[0] + "]]\n\n"
            if registry == "npm":
                # A conflicting version can be nested in node_modules, outside the Rojo mapping.
                body = f'''local runtime = {imports["npm"]}
assert(
	runtime:GetAttribute("InkVersion") == script.Parent:GetAttribute("InkVersion"),
	"Install matching versions of @yuna0x0/ink-luau and @yuna0x0/ink-roblox"
)
return require(runtime)
'''
            else:
                body = "return require(" + imports[registry] + ")\n"
            (src / "ink.luau").write_text(header + body)
    if registry == "npm":
        for file in ("package.json", "index.d.ts"):
            shutil.copyfile(module / file, folder / file)
    elif registry == "wally":
        shutil.copyfile(module / "wally.toml", folder / "wally.toml")
        if kind == "ink":
            project["tree"]["$path"] = "src"
            del project["tree"]["$attributes"]
        else:
            project = {"name": names[kind], "tree": {"$path": "src"}}
        write_json(folder / "default.project.json", project)
    else:
        data = (module / "pesde.toml").read_text()
        if kind == "ink" and parent.name == "game":
            data = data.replace('environment = "luau"', 'environment = "roblox"\nbuild_files = ["src"]', 1)
            data = data.replace('"src/**/*.luau"]', '"src/**/*.luau", "src/*.json"]')
        elif kind == "ink":
            (src / "init.meta.json").unlink()
        (folder / "pesde.toml").write_text(data)
    return folder


def pesde(group, members, environment):
    parent = out / "pesde" / group
    for kind in members:
        stage(parent, kind, "pesde")
    # Workspace dependencies are rewritten to exact registry versions on publish.
    (parent / "pesde.toml").write_text(
        'name = "yuna0x0/build"\nprivate = true\nversion = "0.0.0"\n'
        f'workspace_members = {json.dumps(members)}\n[target]\nenvironment = "{environment}"\n'
        '[indices]\ndefault = "https://github.com/pesde-pkg/index"\n')
    if group == "game":
        with (parent / "pesde.toml").open("a") as file:
            file.write('[dependencies]\nInkRoblox = { workspace = "yuna0x0/ink_roblox", version = "=" }\n'
                       'InkDebugger = { workspace = "yuna0x0/ink_debugger", version = "=", target = "roblox_server" }\n')
    run("pesde", "install", cwd=parent)
    for kind in members:
        folder = parent / kind
        run("pesde", "publish", "--dry-run", cwd=folder)
        check(folder / "package.tar.gz", folder, "pesde.toml", kind)


def pack_npm(kind):
    folder = stage(out / "npm", kind, "npm")
    tarball = out / (kind + ".tgz")
    run("pnpm", "pack", "--ignore-scripts", "--out", tarball, cwd=folder)
    check(tarball, folder, "package.json", kind)
    run("npm", "stage", "publish", tarball, "--dry-run", "--offline", "--provenance", "--ignore-scripts", "--access", "public",
        "--registry=https://registry.npmjs.org/", cwd=out)
    digest = hashlib.sha256(tarball.read_bytes()).hexdigest()
    if os.getenv("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a") as output:
            print(f"{kind}_sha256={digest}", file=output)
    print(f"{kind} SHA-256: {digest}")


names = {"ink": "ink", "roblox": "ink-roblox", "debugger": "ink-debugger", "cli": "ink-cli"}
npm_names = {"ink": "ink-luau", "roblox": "ink-roblox", "debugger": "ink-roblox-debugger"}
projects = {"ink": "default", "roblox": "roblox", "debugger": "debugger"}
workspace = json.loads(Path("package.json").read_text())
require(workspace.get("private") is True, "Keep the repository root private on npm")
version = workspace["version"]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--npm-only", action="store_true")
parser.add_argument("--output", type=Path, help="New output directory")
args = parser.parse_args()
Path("build").mkdir(exist_ok=True)
if args.output:
    out = args.output.resolve()
    out.mkdir(parents=True)
else:
    out = Path(tempfile.mkdtemp(prefix="registry-", dir="build")).resolve()
print(f"Preparing {out}", flush=True)
for kind in projects:
    pack_npm(kind)
    if not args.npm_only:
        folder = stage(out / "wally", kind, "wally")
        archive = out / (kind + ".zip")
        run("wally", "package", "--output", archive, cwd=folder)
        check(archive, folder, "wally.toml", kind)
if not args.npm_only:
    pesde("game", ["ink", "roblox", "debugger"], "roblox")
    pesde("tools", ["ink", "cli"], "lune")
print(f"Checked v{version} in {out}")
