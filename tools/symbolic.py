"""Load pinned EVM bytes into a temporary Halmos project."""
import json
import shlex
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from verify import ROOT, read_code, check


def prove(work):
    src = work / "src"
    src.mkdir()
    shutil.copy(ROOT / "src/IMemeLab.sol", src)
    shutil.copy(ROOT / "tools/LedgerSymbolic.sol", src)
    (work / "foundry.toml").write_text(
        '[profile.default]\nsolc_version="0.8.37"\nevm_version="paris"\noptimizer=true\n',
        encoding="ascii")
    core = read_code("core", "runtime").hex()
    proxy = read_code("proxy", "creation").hex()
    (src / "Archive.sol").write_text(f"""// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.37;
library Archive {{
    function core() internal pure returns (bytes memory) {{ return hex"{core}"; }}
    function proxy() internal pure returns (bytes memory) {{ return hex"{proxy}"; }}
}}
""", encoding="ascii")
    z3 = shutil.which("z3", path=str(Path(sys.prefix) / "bin")) or shutil.which("z3")
    check(z3, "Install the Z3 executable")
    subprocess.run(["halmos", "--contract", "LedgerSymbolic", "--solver-command", shlex.quote(Path(z3).as_posix()),
                    "--no-status", "--loop", "4", "--json-output", "results.json"],
                   cwd=work, check=True)
    results = json.loads((work / "results.json").read_bytes())
    validate(results)


def validate(results):
    check(results["exitcode"] == 0, "Symbolic verification failed")
    cases = results["test_results"]["src/LedgerSymbolic.sol:LedgerSymbolic"]
    expected = {"check_transfer(uint96,uint96)", "check_burn(uint96,uint96)"}
    check(len(cases) == len(expected) and {r["name"] for r in cases} == expected, "Missing proof")
    for case in cases:
        total, completed, stuck = case["num_paths"]
        check(case["exitcode"] == 0 and case["num_bounded_loops"] == 0
              and case["num_models"] == 0 and total >= completed >= 2 and stuck == 0,
              "Incomplete proof: " + case["name"])


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as folder:
        prove(Path(folder))
