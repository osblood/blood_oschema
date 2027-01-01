# How It Was Tested

## The Rust library was the judge

The parser and the generator are Blood only. Rust was used to check them, from outside, and nothing of it is in the product.

| Test | Result |
|---|---|
| The id and shape of every method of every service, Blood parser and Rust parser | 7,889 of 7,889 the same |
| The same, but from the compiled Blood types | 7,889 of 7,889 the same |
| One field changed in a schema on purpose | 66 differences: the test can fail |
| 27 wrong schemas | 24 refused by both. Two refused only by Blood, which is stricter. One was not wrong after all |
| Packed values with every kind of field | the same bytes |
| 11 ids of `logs` | known to the hero_proc that runs here |
| A client in Rust (`herolib_rpc`) with a server in Blood: calls, errors, sessions and live streams | works: it cannot tell it from a server in Rust |
| About 195 real log entries of hero_proc, in and out again | the same bytes |

The bytes and ids are written down in `cases`. So `blood test` checks them without Rust.

## Faults that testing found

All of these are solved.

| Fault | Found by |
|---|---|
| Events that came right behind the answer were lost | the first stream that ran |
| Who came back just after the end of a stream waited for ever | reading the specs once more |
| An event could have the id of an older one | comparing with the Rust code |
| INFO made its answer again each time, four times slower | measuring next to hero_proc |
| A server that could not start waited for a signal | reading the code |

## Speed

One client in Rust, the same for both, on one machine. INFO is the smallest question: it measures the socket and the server, and no real work.

| | Blood | hero_proc (Rust) |
|---|---|---|
| one caller | 65,000 per second | 96,000 |
| 32 callers at once | 357,000 per second | 598,000 |

The Blood server also did 54,000 real calls (`log_count` on an empty list) per second for one caller, and 325,000 for 32. That includes the check of the session.

*Measured on 28 December 2026 on a Linux machine that others use too: the middle of three rounds for one caller, the mean of three for 32. When it was busy, both were much slower and about equal.*

## Run it

```bash
make check                  # everything compiles
make test
make test-compat            # Blood and Rust write the same documents
```

In `blood_planner`, with a whole service: `make test-integration` runs it under hero_proc, and `make test-compat` compares its answers and its file with Rust.

What is said here about `logs` was measured with the first service, the domain `logs` of hero_proc. It is no longer in the repo, but in Git: commit 2379966.

## Not tested

- days of work without a stop
- a machine that loses its power
- another machine than Linux on x86-64
- two Heroes. Calls through the router were not tried, only the questions about sessions
