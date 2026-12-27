"""Change core semantics in memory and run regression tests in a disposable project."""
import argparse
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

from verify import ROOT, check, compile_contract

CORE = "contracts/ERC1155CreatorImplementation.sol"
BASE = "contracts/core/CreatorCore.sol"
CASES = {
    "testMintAndBurnToZeroThenReissue": (CORE, "_totalSupply[id] -= amount;", "_totalSupply[id] += amount;"),
    "testBatchMintTransferAndBurn": (CORE, "_totalSupply[ids[i]] += amounts[i];",
                                     "_totalSupply[ids[i]] += amounts[0];"),
    "testMetadataPriority": (BASE, "tokenId.toString()", "(tokenId+1).toString()"),
    "testSplitRoyaltiesAndLimit": (BASE, "totalBasisPoints < 10000", "totalBasisPoints <= 10000"),
    "testRoyaltyPrecedence": (BASE, "bps[0]*value/10000", "bps[0]*value/10001"),
}


def run(folder, pattern):
    result = subprocess.run(["forge", "test", "--match-test", pattern, "--json"],
                            cwd=folder, stdout=subprocess.PIPE, check=False)
    suites = json.loads(result.stdout)
    tests = {test.split("(")[0]: row["status"] for suite in suites.values()
             for test, row in suite["test_results"].items()}
    return result.returncode, tests


def prepare(folder):
    for name in ("test", "src", "lib/forge-std/src"):
        shutil.copytree(ROOT / name, folder / name)
    shutil.copy(ROOT / "foundry.toml", folder)
    for path in (ROOT / "mainnet").glob("*/*.hex"):
        dest = folder / path.relative_to(ROOT)
        dest.parent.mkdir(exist_ok=True, parents=True)
        shutil.copy(path, dest)


def campaign(folder, solc):
    prepare(folder)
    status, tests = run(folder, "^(" + "|".join(CASES) + r")\(")
    check(status == 0 and tests == dict.fromkeys(CASES, "Success"), "Baseline failed")
    for test, change in CASES.items():
        runtime = compile_contract("core", solc, change)["deployedBytecode"]["object"]
        (folder / "mainnet/core/runtime.hex").write_text("0x" + runtime + "\n", encoding="ascii")
        status, tests = run(folder, "^" + test + r"\(")
        check(status == 1 and tests == {test: "Failure"}, f"Mutation survived or run failed: {test}")
        print("Detected:", test)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--solc", default="solc")
    with tempfile.TemporaryDirectory() as scratch:
        campaign(Path(scratch), parser.parse_args().solc)
