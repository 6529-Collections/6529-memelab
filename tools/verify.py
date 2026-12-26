"""Recompile the Ethereum archive with native solc 0.8.17 and compare the artifacts."""
import argparse
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = ROOT / "mainnet"
MANIFEST = json.loads((ARCHIVE / "manifest.json").read_bytes())
CONTRACTS = MANIFEST["contracts"]
PARTIAL = {"claim-44e9", "burn-fa1b", "burn-de65", "burn-fc29", "library-70b4"}
REGISTRIES = {"claim-44e9": [0], "claim-e7d3": [0], "claim-db8d": [0], "claim-26bb": [1, 2]}


def check(ok, message):
    if not ok:
        raise ValueError(message)


def keccak(data):
    return subprocess.check_output(["cast", "keccak"], input=b"0x" + data.hex().encode()).decode().strip()


def read_code(name, kind):
    return bytes.fromhex((ARCHIVE / name / (kind + ".hex")).read_text().strip()[2:])


def compile_contract(name, solc, mutation=None):
    path = ARCHIVE / name
    meta = json.loads((path / "metadata.json").read_bytes())
    settings = dict(meta["settings"])
    target, contract = CONTRACTS[name]["target"].split(":")
    check(settings.pop("compilationTarget") == {target: contract}, "Compilation target")
    check(meta["compiler"]["version"] == "0.8.17+commit.8df45f5f", "Compiler version")
    libs = {}
    for key, address in settings["libraries"].items():
        unit, lib = key.split(":")
        libs.setdefault(unit, {})[lib] = address
    settings["libraries"] = libs
    settings["outputSelection"] = {target: {contract: [
        "metadata", "abi", "storageLayout", "evm.bytecode", "evm.deployedBytecode"
    ]}}
    base = path / "sources"
    sources = {p.relative_to(base).as_posix(): {"content": p.read_bytes().decode()}
               for p in base.rglob("*.sol")}
    check(sources.keys() == meta["sources"].keys(), "Source inventory")
    if mutation:
        unit, before, after = mutation
        text = sources[unit]["content"]
        check(text.count(before) == 1, "Ambiguous mutation")
        sources[unit]["content"] = text.replace(before, after)
    request = dict(language="Solidity", sources=sources, settings=settings)
    result = json.loads(subprocess.check_output([solc, "--standard-json"],
                                                input=json.dumps(request).encode()))
    for diagnostic in result.get("errors", []):
        check(diagnostic["severity"] != "error", diagnostic["formattedMessage"])
    artifact = result["contracts"][target][contract]
    if not mutation:
        check(json.loads(artifact["metadata"]) == meta, "Compiled metadata")
        check(artifact["abi"] == json.loads((ROOT / "abi" / (name + ".json")).read_bytes()), "ABI")
        if name == "core":
            check(artifact["storageLayout"] == json.loads((path / "storage.json").read_bytes()),
                  "Storage layout")
    return artifact["evm"]


def compare(name, built, expected):
    if name in PARTIAL:
        # Only the 32-byte IPFS digest may differ, at the end of the runtime.
        check(built[-53:-43] == bytes.fromhex("a2646970667358221220"), "IPFS prefix")
        check(built[-11:] == bytes.fromhex("64736f6c63430008110033"), "solc suffix")
        check(built[-43:-11] != expected[-43:-11], "Reclassify exact match")
        built = built[:-43] + expected[-43:-11] + built[-11:]
    check(built == expected, name + " bytecode")


def verify(name, entry, solc):
    evm = compile_contract(name, solc)
    args = bytes.fromhex(entry["constructorArguments"][2:])
    init = read_code(name, "creation")
    code = read_code(name, "runtime")
    check(entry["match"] == ("match" if name in PARTIAL else "exact_match"), "Match class")
    check(keccak(init) == entry["creationHash"] and keccak(code) == entry["runtimeHash"], "Hash")
    check(init.endswith(args), "Constructor arguments")
    compare(name, bytes.fromhex(evm["bytecode"]["object"]), init[:len(init) - len(args)])
    if "factory" in entry:
        payload = b"".join(bytes.fromhex(entry[k][2:]) for k in ("factory", "salt", "creationHash"))
        check(keccak(b"\xff" + payload)[-40:] == entry["address"][2:].lower(), "CREATE2")
    obj = evm["deployedBytecode"]
    runtime = bytearray.fromhex(obj["object"])
    if name.startswith("library-"):
        check(runtime[:21] == b"\x73" + bytes(20), "Library address placeholder")
        runtime[1:21] = bytes.fromhex(entry["address"][2:])
    refs = obj["immutableReferences"]
    for key, index in zip(sorted(refs, key=int), REGISTRIES.get(name, []), strict=True):
        word = args[index * 32:index * 32 + 32]
        for span in refs[key]:
            check(len(word) == span["length"] == 32, "Immutable width")
            runtime[span["start"]:span["start"] + 32] = word
    compare(name, bytes(runtime), code)
    print(f"{name}: {len(code)} bytes, " + ("IPFS digest differs" if name in PARTIAL else "exact"))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--solc", default="solc")
    args = parser.parse_args()
    check(MANIFEST["chainId"] == 1 and MANIFEST["block"] == 26710761, "Snapshot")
    check(set(CONTRACTS) == PARTIAL | set(REGISTRIES) | {"proxy", "core", "library-f56d"},
          "Contract inventory")
    for key, item in CONTRACTS.items():
        verify(key, item, args.solc)
