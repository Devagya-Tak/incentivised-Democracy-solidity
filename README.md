# 🗳️ DecentralisedVoting

A decentralised, on-chain voting system built in Solidity where candidates register by staking ETH, voters pay a small fee to cast votes, and the winning candidate's supporters share the prize pool at the end of each round.

---

## 📋 Overview

| Property | Value |
|---|---|
| Contract Name | `DecentralisedVoting` |
| Solidity Version | `^0.8.0` |
| License | MIT |
| Max Candidates | 10 |
| Max Voters per Round | 100 |
| Candidate Registration Fee | `1 ETH` |
| Voting Fee | `0.1 ETH` |

---

## ⚙️ How It Works

### 1. Candidate Registration
- Any address can register as a candidate by calling `landCandidate()` and paying exactly **1 ETH**.
- A maximum of **10 candidates** can register per round.
- Each address can only register once.

### 2. Casting a Vote
- Voters call `casteVote(address _candidate)` and pay exactly **0.1 ETH**.
- The candidate address must be a registered candidate's wallet.
- Each address can only vote once per round.
- A maximum of **100 votes** can be cast per round.

### 3. Round Settlement (triggered at the 100th vote)
When the 100th vote is cast, the contract automatically:

| Recipient | Amount |
|---|---|
| 🏆 Winning Candidate | 20% of total balance |
| 👑 Contract Owner | 10% of total balance |
| ✅ Voters who backed the winner | Remaining 70% split equally |
| Any leftover dust | Sent to owner |

> ⚠️ The 100th voter must have at least **300,000 gas** remaining to trigger settlement.

---

## 🔧 Functions

### `landCandidate(string memory _names)` — `payable`
Registers the caller as a candidate.
- **Requires:** `msg.value == 1 ether`
- **Requires:** Fewer than 10 candidates already registered
- **Requires:** Caller not already registered

### `casteVote(address _selectedCandidateByVoter)` — `payable`
Casts a vote for a registered candidate.
- **Requires:** `msg.value == 0.1 ether`
- **Requires:** Target address is a registered candidate
- **Requires:** Caller has not already voted
- **Requires:** Fewer than 100 votes already cast

---

## 📦 State Variables

| Variable | Type | Description |
|---|---|---|
| `owner` | `address` | Deployer of the contract |
| `fee` | `uint256` | Public voting fee (0.1 ETH) |
| `candidates` | `Candidate[]` | List of all registered candidates |
| `voters` | `Voter[]` | List of all voters |
| `winningVoters` | `Voter[]` | Voters who backed the winner |

---

## 🚀 Deployment

1. Deploy `DecentralisedVoting` with no constructor arguments.
2. The deployer becomes the `owner`.
3. Candidates register via `landCandidate()`.
4. Voters cast votes via `casteVote()`.
5. Settlement is automatic at 100 votes.

---

## ⚠️ Important Notes

- There is **no reset mechanism** — each deployment is a single round.
- In case of a **tie**, the candidate with the lowest index in the array wins (first registered wins ties).
- The 100th voter bears the gas cost of the entire settlement loop — ensure sufficient gas.
- Funds are distributed atomically; if any transfer fails, the entire transaction reverts.

---

## 📄 License

MIT
