"""Derive addresses, selectors, access rules and log topics from the pinned artifacts."""
import argparse
import json
import re
from verify import ROOT, CONTRACTS, check, keccak, read_code
from coverage import signature

ROLES = {
    "Owner": "transferOwnership renounceOwnership approveAdmin revokeAdmin",
    "Owner or admin": ("mintBaseNew mintBaseExisting registerExtension blacklistExtension "
                       "unregisterExtension setApproveTransfer setBaseTokenURI setTokenURIPrefix "
                       "setTokenURI setMintPermissions setRoyalties setRoyaltiesExtension"),
    "Registered extension": ("mintExtensionExisting mintExtensionNew setApproveTransferExtension "
                             "setBaseTokenURIExtension setTokenURIExtension setTokenURIPrefixExtension"),
    "Holder or operator": "safeTransferFrom safeBatchTransferFrom burn",
    "Caller for own account": "setApprovalForAll",
    "Once at construction": "initialize",
}


def role(item):
    if item["stateMutability"] in ("view", "pure"):
        return "Read"
    access, = [label for label, names in ROLES.items() if item["name"] in names.split()]
    return access


def table(rows):
    return "\n".join("| " + " | ".join(row) + " |" for row in rows)


def reference():
    addresses = [["Contract", "Address", "Deployment block", "Runtime bytes", "Source match"],
                 ["---", "---", "---:", "---:", "---"]]
    for name, item in CONTRACTS.items():
        source = item["target"].split(":")[0]
        addr = item["address"]
        tx = item["transaction"]
        addresses.append([f"[{name}](../mainnet/{name}/sources/{source})",
                          f"[`{addr}`](https://etherscan.io/address/{addr}#code)",
                          f"[{item['deployedAt']:,}](https://etherscan.io/tx/{tx})",
                          f"{len(read_code(name, 'runtime')):,}",
                          "Exact" if item["match"] == "exact_match" else "IPFS digest differs"])
    functions = [["Signature", "Selector", "Caller"], ["---", "---", "---"]]
    events = [["Signature", "Topic 0", "Indexed fields"], ["---", "---", "---"]]
    for name in ("proxy", "core"):
        for item in json.loads((ROOT / f"abi/{name}.json").read_bytes()):
            if item["type"] not in ("function", "event"):
                continue
            sig = signature(item)
            digest = keccak(sig.encode())
            if item["type"] == "event":
                fields = [i["name"] for i in item["inputs"] if i["indexed"]]
                events.append([f"`{sig}`", f"`{digest}`", ", ".join(fields) or "None"])
            else:
                functions.append([f"`{sig}`", f"`{digest[:10]}`", role(item)])
    return f"""# Ethereum reference

MemeLab delegates calls to the core. Read the [collection rules](spec/README.md)
for token ownership and other conditions on a caller.

## Deployments

{table(addresses)}

## Collection calls

{table(functions)}

## Collection events

{table(events)}

[Rebuild these tables](../tools/reference.py) with `python tools/reference.py --write`.
"""


def traceability():
    tests = set()
    for folder in ("test", "fork"):
        for source in (ROOT / folder).glob("*.t.sol"):
            tests.update(re.findall(r"function ((?:test|invariant_)\w+)\(", source.read_text()))
    spec = (ROOT / "docs/spec/README.md").read_text(encoding="utf8")
    rows = [line for line in spec.splitlines() if re.match(r"^\| [A-Z]+-\d+ ", line)]
    ids = [line.split("|")[1].strip() for line in rows]
    check(len(ids) == len(set(ids)) and ids, "Missing or duplicate rule IDs")
    cited = set()
    for row in rows:
        names = set(re.findall(r"`((?:test|invariant_)\w+)`", row))
        check(names and names <= tests, "Missing test for " + row)
        cited.update(names)
    check(cited == tests, f"Unmapped tests: {tests - cited}")
    print(f"{len(ids)} rules, {len(cited)} tests")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    path = ROOT / "docs/reference.md"
    output = reference().encode()
    if parser.parse_args().write:
        path.parent.mkdir(exist_ok=True)
        path.write_bytes(output)
    else:
        check(path.read_bytes() == output, "Stale reference")
        traceability()
