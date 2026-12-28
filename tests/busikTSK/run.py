"""Run from any directory with Python 3 and texlua or Lua 5.3+."""
import json
import shutil
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory


def lua_value(value):
    if isinstance(value, dict):
        return "{" + ",".join(
            "[" + lua_value(k) + "]=" + lua_value(v) for k, v in value.items()
        ) + "}"
    if isinstance(value, list):
        return "{" + ",".join(map(lua_value, value)) + "}"
    if value is None:
        return "nil"
    return json.dumps(value, ensure_ascii=False, allow_nan=False)


def run():
    here = Path(__file__).resolve().parent
    root = here.parents[1]
    addon = root / "addons" / "busikTSK"
    engine = shutil.which("texlua") or shutil.which("lua")
    if not engine:
        raise SystemExit("Install texlua or Lua 5.3+")
    with TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        for name in ["AXAHUB_TCK.lua", "TCK_Models.glb"]:
            shutil.copyfile(addon / name, tmp / name)
        model = (tmp / "TCK_Models.glb").read_bytes()
        length = int.from_bytes(model[12:16], "little")
        doc = json.loads(model[20:20 + length])
        (tmp / "glb.lua").write_text("return " + lua_value(doc), encoding="utf-8")
        relay = root / "server" / "busikTSK" / "GarageRelay.server.lua"
        shutil.copyfile(relay, tmp / "relay.lua")
        shutil.copyfile(root / "hub" / "busikTSK" / "GarageBridge.lua", tmp / "bridge.lua")
        (tmp / "syntax.lua").write_text('assert(loadfile("relay.lua"))', encoding="utf-8")
        subprocess.run([engine, "syntax.lua"], cwd=tmp, check=True)
        if node := shutil.which("node"):
            for scenario in ("normal", "upstream", "downstream", "ws"):
                subprocess.run([node, str(here / "pair.mjs"), engine, scenario], cwd=tmp, check=True)
        packets = tmp / "field.jsonl"
        subprocess.run([engine, str(here / "simulation.lua"), "builtin", "http", str(packets), "field"], cwd=tmp, check=True)
        if node:
            subprocess.run([node, str(here / "packets.mjs"), str(packets)], check=True)
        for assets, link in [("builtin", "offline"), ("builtin", "http"), ("glb", "ws")]:
            print(assets, link, flush=True)
            command = [engine, str(here / "simulation.lua"), assets, link]
            packets = tmp / "packets.jsonl"
            verify = link != "offline" and shutil.which("node")
            if verify:
                command.append(str(packets))
            subprocess.run(command, cwd=tmp, check=True)
            if verify:
                subprocess.run([verify, str(here / "packets.mjs"), str(packets)], check=True)


if __name__ == "__main__":
    run()
