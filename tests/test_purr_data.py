"""Test PURR's actual seed examples and offline data CLI; not frontend inference."""
import json
from pathlib import Path
import subprocess as sp
import sys
import tempfile

from test_fused_seed import elf

ROOT = Path(__file__).resolve().parents[1]
PURR = ROOT / "tools/purr"
SEED = ROOT / "frontend/seed"

def main():
    examples = json.loads((PURR/"examples.json").read_text())["items"]
    anchors = json.loads((PURR/"anchors.json").read_text())["items"]
    assert examples and anchors
    assert len({x["id"] for x in examples}) == len(examples)
    assert len({x["from"] for x in anchors}) == len(anchors)
    assert all(x["fix"] is False for x in anchors)
    command = [sys.executable,str(PURR/"purr.py")]
    for args in (["card","--json"],["anchors"],["anchor","fn"],["examples"],["examples","hello_world"]):
        result = json.loads(sp.check_output(command+args))
        assert result["ok"] and result["tool"] == "niron-purr" and result["items"]
    absent = sp.run(command+["anchor","__not_found__"],capture_output=True)
    assert absent.returncode == 2 and not json.loads(absent.stdout)["ok"]
    count = 0
    with tempfile.TemporaryDirectory() as td:
        tmp=Path(td)
        for profile,name in (("fused-minimal","fused-x86_64-linux"),("fused-keywords","fused-keywords-x86_64-linux")):
            obj=tmp/"seed.o"
            exe=tmp/"seed"
            sp.run(["as","--64","-o",str(obj),str(SEED/(name+".S"))],check=True)
            sp.run(["objcopy","-O","binary","-j",".text",str(obj),str(exe)],check=True)
            exe.chmod(0o755)
            for ex in examples:
                if profile not in ex["profiles"]:
                    continue
                for target in ("x","a"):
                    p=sp.run([str(exe),target],input=ex["source"].encode(),capture_output=True,timeout=5)
                    expected=ex["expected"]
                    stdout=elf(target,expected["u64"]) if expected["exit"]==0 else b""
                    assert (p.returncode,p.stdout,p.stderr)==(expected["exit"],stdout,b""),(ex,profile,target)
                    count+=1
    print(f"PURR: {len(anchors)} suggestion-only anchors, {len(examples)} examples, {count} native compiler/output oracle checks")

if __name__=="__main__":
    main()
