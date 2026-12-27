"""Run the manual operator campaign against a disposable copy of the archived core."""
import argparse
import hashlib
import json
import re
import subprocess
import tempfile
from pathlib import Path

from mutation import BASE, CORE, prepare
from verify import ARCHIVE, ROOT, check, compile_contract, read_code

REPORT = ROOT / "docs/testing/mutations.json"
# One edit per matched operator, in source order. Exclude loop headers.
REPLACE = {"==": "!=", "!=": "==", ">": ">=", "<": "<=", ">=": ">", "<=": "<",
           "&&": "||", "||": "&&", "+=": "-=", "-=": "+=", "/10000": "/10001"}
OPERATORS = re.compile(r"==|!=|>=|<=|&&|\|\||\+=|-=|/10000|<|>")
SCOPES = {CORE: [(198, 284), (300, 303), (384, 413)], BASE: [(235, 252), (277, 326), (357, 363)]}


def inventory():
    for source, ranges in SCOPES.items():
        content = (ARCHIVE / "core/sources" / source).read_bytes().decode()
        lines = content.splitlines(keepends=True)
        for start, end in ranges:
            for number in range(start, end + 1):
                line = lines[number - 1]
                if not line.lstrip().startswith(("if (", "} else if (", "require(", "_totalSupply[",
                                                 "totalBasisPoints +=", "return (receivers[0]")):
                    continue
                for match in OPERATORS.finditer(line.split('"')[0]):
                    op = match.group()
                    # Add context until the replacement is unambiguous.
                    before = line
                    for extra in range(number - 2, -1, -1):
                        if content.count(before) == 1:
                            break
                        before = lines[extra] + before
                    changed = line[:match.start()] + REPLACE[op] + line[match.end():]
                    key = f"{Path(source).stem}:{number}:{match.start() + 1} {op} to {REPLACE[op]}"
                    yield key, (source, before, before[:-len(line)] + changed)


def trial(folder):
    result = subprocess.run(["forge", "test", "--match-path", "test/{Collection,Extensions,Replay}.t.sol",
                             "--fuzz-runs", "16", "--fuzz-seed", "0x6529", "--json"],
                            cwd=folder, stdout=subprocess.PIPE, timeout=120)
    return classify(json.loads(result.stdout), result.returncode)


def classify(suites, status):
    cases = {}
    for suite, data in suites.items():
        for name, record in data["test_results"].items():
            check(name.startswith("test") and record["status"] in {"Success", "Failure"}, name)
            if record["status"] == "Failure":
                reason = record["reason"]
                check(reason and not re.search(
                    r"out.?of.?gas|stack overflow|failed to (run|read|write)|timeout|"
                    r"too many .*reject|internal error|cheatcode failed|setUp failed", reason, re.I),
                    f"Unexpected test error in {name}: {reason}")
            cases[f"{suite}:{name}"] = record["status"]
    failed = sorted(name for name, status in cases.items() if status == "Failure")
    check(cases and status == int(bool(failed)), "Unexpected forge outcome")
    return set(cases), failed


def measure(folder, solc):
    prepare(folder)
    cases, failures = trial(folder)
    expected = set()
    for stem in ("Collection", "Extensions", "Replay"):
        source = (folder / f"test/{stem}.t.sol").read_text(encoding="utf8")
        expected.update(re.findall(r"function (test\w+)\(", source))
    names = {key.rsplit(":", 1)[1].split("(")[0] for key in cases}
    check(not failures and names == expected and len(cases) == len(expected) >= 22,
          "Baseline failed or incomplete")
    seen = {read_code("core", "runtime")[:-53]: "original"}
    results = {}
    for key, edit in inventory():
        runtime = compile_contract("core", solc, edit)["deployedBytecode"]["object"]
        bytecode = bytes.fromhex(runtime)
        check(bytecode[-2:] == b"\x00\x33" and len(bytecode) > 53, "Unexpected metadata")
        executable = bytecode[:-53]
        if executable in seen:
            row = {"duplicate": seen[executable]}
        else:
            seen[executable] = key
            (folder / "mainnet/core/runtime.hex").write_text("0x" + runtime + "\n", encoding="ascii")
            tested, failures = trial(folder)
            check(tested == cases, "Test set changed")
            row = {"sha256": hashlib.sha256(executable).hexdigest(), "failures": failures}
        print(key, len(row.get("failures", [])), flush=True)
        results[key] = row
    return results


def compare(rows, baseline):
    keys = [key for key, _ in inventory()]
    check(keys and list(rows) == list(baseline) == keys, "Mutation inventory changed")
    detected = distinct = 0
    hashes = set()
    for key, row in rows.items():
        old = baseline[key]
        if "duplicate" in old or "duplicate" in row:
            check(row == old, f"Executable changed or repeated: {key}")
            continue
        for item in (row, old):
            check(set(item) == {"sha256", "failures"} and isinstance(item["sha256"], str),
                  f"Invalid measurement: {key}")
        check(row["sha256"] == old["sha256"] and re.fullmatch("[0-9a-f]{64}", row["sha256"])
              and row["sha256"] not in hashes, f"Executable changed or repeated: {key}")
        hashes.add(row["sha256"])
        for item in (row, old):
            names = item["failures"]
            check(isinstance(names, list) and all(re.fullmatch(r"test/\w+\.t\.sol:\w+:test\w+\(.*\)", n)
                                                  for n in names), "Invalid detection record")
        check(not old["failures"] or row["failures"], f"Lost detection: {key}")
        distinct += 1
        detected += bool(row["failures"])
    check(distinct == 58 and detected >= 56, "Review the 56/58 mutation floor")
    print(f"{len(rows)} edits, {detected}/{distinct} distinct changes detected")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--solc", default="solc")
    parser.add_argument("--inventory", action="store_true")
    parser.add_argument("--output", type=Path, help="Save a new measurement for review")
    args = parser.parse_args()
    if args.inventory:
        saved = json.loads(REPORT.read_bytes())
        compare(saved, saved)
    else:
        with tempfile.TemporaryDirectory() as scratch:
            measured = measure(Path(scratch), args.solc)
        if args.output:
            compare(measured, measured)
            args.output.write_text(json.dumps(measured, indent=2) + "\n", encoding="utf8", newline="\n")
        else:
            compare(measured, json.loads(REPORT.read_bytes()))
