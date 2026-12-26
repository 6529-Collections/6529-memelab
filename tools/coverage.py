"""Check both interface snapshots and successful calls in actual Foundry traces."""
import json
import subprocess
from verify import ROOT, CONTRACTS, check, read_code


def signature(item):
    return item["name"] + "(" + ",".join(i["type"] for i in item["inputs"]) + ")"


def functions(abi):
    def types(args):
        return [(a["type"], types(a.get("components", []))) for a in args]

    return {signature(item): (item["stateMutability"], types(item["inputs"]), types(item["outputs"]))
            for item in abi if item["type"] == "function"}


def interface(name, archives, subset=False):
    artifact = json.loads((ROOT / f"out/{name}.sol/{name}.json").read_bytes())
    expected = functions([item for key in archives
                          for item in json.loads((ROOT / f"abi/{key}.json").read_bytes())])
    actual = functions(artifact["abi"])
    if subset:
        expected = {k: expected[k] for k in actual}
    check(actual == expected, name + " ABI drift")
    return artifact["methodIdentifiers"]


def hits(suites):
    init = "0x" + read_code("proxy", "creation").hex()
    core = CONTRACTS["core"]["address"].lower()
    found = set()
    for suite in suites.values():
        for result in suite["test_results"].values():
            check(result["status"] == "Success", "Test failed")
            proxies = set()
            for _, arena in result["traces"]:
                for node in arena["arena"]:
                    trace = node["trace"]
                    if not trace["success"]:
                        continue
                    target = trace["address"].lower()
                    if trace["kind"] == "CREATE" and trace["data"] == init:
                        proxies.add(target)
                    if target in proxies or (target == core and trace["kind"] == "DELEGATECALL"):
                        found.add(trace["data"][2:10])
    return found


if __name__ == "__main__":
    traces = subprocess.check_output(["forge", "test", "-vvvv", "--json", "--fuzz-runs", "1",
                                      "--no-match-test", "^invariant"], cwd=ROOT)
    selectors = interface("IMemeLab", ["core", "proxy"])
    interface("IClaim", ["claim-26bb"], subset=True)
    reached = hits(json.loads(traces))
    missing = [sig for sig, value in selectors.items() if value not in reached]
    check(not missing, f"No successful call to {missing}")
    print(f"All {len(selectors)} collection selectors reached")
