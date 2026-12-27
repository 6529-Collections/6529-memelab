"""Replay a seeded independent ledger against the archive in a private Py-EVM chain."""
import argparse
from collections import Counter
from random import Random

from eth_abi import decode, encode
from eth_tester import EthereumTester, PyEVMBackend
from eth_utils import keccak

from verify import CONTRACTS, check, read_code


def calldata(signature, *args):
    types = signature.split("(")[1][:-1].split(",")
    return "0x" + (keccak(text=signature)[:4] + encode(types, args)).hex()


class Ledger:
    def __init__(self):
        state = PyEVMBackend.generate_genesis_state()
        core = bytes.fromhex(CONTRACTS["core"]["address"][2:])
        state[core] = dict(balance=0, nonce=1, code=read_code("core", "runtime"), storage={})
        self.evm = EthereumTester(backend=PyEVMBackend(genesis_state=state))
        self.owner, *self.players = self.evm.get_accounts()[:5]
        self.tx = {"from": self.owner, "gas": 6_000_000}
        init = "0x" + read_code("proxy", "creation").hex()
        self.tx["to"] = self.send(self.owner, init)["contract_address"]
        check(self.evm.get_code(self.tx["to"]) == "0x" + read_code("proxy", "runtime").hex(),
              "Unexpected proxy runtime")
        self.holdings = Counter()
        self.supply = Counter()
        self.seen = Counter()
        for token, player in enumerate(self.players, 1):
            units = token * 7
            self.send(self.owner, calldata("mintBaseNew(address[],uint256[],string[])",
                                           [player], [units], []))
            self.holdings[player, token] = self.supply[token] = units
        self.compare()

    def send(self, sender, data, succeeds=True):
        tx = self.evm.send_transaction({**self.tx, "from": sender, "data": data})
        receipt = self.evm.get_transaction_receipt(tx)
        check(receipt["status"] == int(succeeds), f"Unexpected transaction status for {data[:10]}")
        return receipt

    def compare(self):
        pairs = [(p, t) for p in self.players for t in self.supply]
        people, tokens = zip(*pairs)
        payload = calldata("balanceOfBatch(address[],uint256[])", people, tokens)
        result = self.evm.call({**self.tx, "data": payload})
        actual, = decode(["uint256[]"], bytes.fromhex(result[2:]))
        check(actual == tuple(self.holdings[pair] for pair in pairs), "Balance mismatch")
        for token, total in self.supply.items():
            query = calldata("totalSupply(uint256)", token)
            observed = int(self.evm.call({**self.tx, "data": query}), 16)
            check(observed == total == sum(self.holdings[p, token] for p in self.players),
                  f"Supply mismatch for ID {token}")

    def step(self, rng):
        action = rng.choice(["issue", "move", "burn", "batch"])
        who, other = rng.sample(self.players, 2)
        token, second = rng.sample(list(self.supply), 2)
        if action == "issue":
            units = rng.randint(1, 25)
            self.send(self.owner, calldata("mintBaseExisting(address[],uint256[],uint256[])",
                                           [who], [token], [units]))
            self.holdings[who, token] += units
            self.supply[token] += units
            self.seen[action] += 1
        else:
            ids = [token, second] if action == "batch" else [token]
            amounts = [rng.randint(1, max(1, self.holdings[who, t])) for t in ids]
            if rng.randrange(5) == 0:
                amounts[-1] = self.holdings[who, ids[-1]] + 1
            success = all(self.holdings[who, t] >= n for t, n in zip(ids, amounts, strict=True))
            if action == "move":
                data = calldata("safeTransferFrom(address,address,uint256,uint256,bytes)",
                                who, other, token, amounts[0], b"")
            elif action == "batch":
                data = calldata("safeBatchTransferFrom(address,address,uint256[],uint256[],bytes)",
                                who, other, ids, amounts, b"")
            else:
                data = calldata("burn(address,uint256[],uint256[])", who, ids, amounts)
            self.send(who, data, success)
            self.seen[action if success else action + " refused"] += 1
            if success:
                for t, n in zip(ids, amounts, strict=True):
                    self.holdings[who, t] -= n
                    if action == "burn":
                        self.supply[t] -= n
                    else:
                        self.holdings[other, t] += n
        self.compare()


def replay(seed, steps):
    check(steps > 0, "Positive step count required")
    rng, ledger = Random(seed), Ledger()
    for step in range(1, steps + 1):
        try:
            ledger.step(rng)
        except Exception as exc:
            raise RuntimeError(f"Replay with --seed {seed} --steps {step}") from exc
    print(f"Seed {seed}, {steps} actions", dict(sorted(ledger.seen.items())))
    if steps >= 256:
        check(len(ledger.seen) == 7, "Incomplete run. Expected all successful and refused paths.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--seed", type=int, default=6529)
    parser.add_argument("--steps", type=int, default=512)
    options = parser.parse_args()
    replay(options.seed, options.steps)
