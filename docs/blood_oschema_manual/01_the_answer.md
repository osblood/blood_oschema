# The Answer

**Yes: a Hero service can be written in Blood, and the oschema gives you everything except what the service does.** You write the methods. The types, the packing, the ids, the client and the list of methods come from the schema. The socket, the sessions and the live streams come from one library.

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hoschema` is one of them.

We tried it with the domain `logs` of hero_proc. The result is a server that Hero's own Rust client cannot tell from a Rust one. That first service is no longer in the repo (it is in git, commit 2379966); the example is now the planner, in the repo `blood_planner`.

## What there is

| Folder | What it is | Lines |
|---|---|---|
| `oschema_generator/` | the parser and the generator, written in Blood | 1,690 |
| `lib/rpcbin/` | the shared library, from the repo `blood_lib`: packing, ids, server, client, sessions, live streams | 2,070 |
| `lib/store/` | the rows of a service in SQLite, from `blood_lib` | |
| the repo `blood_planner` | the example service: hero_planner in Blood | 2,400 |
| `cases/` | a schema with every construct, and the bytes that Rust makes of it | |

## What is proven

| Question | Answer |
|---|---|
| Does the Blood parser read our schemas like the Rust one? | 7,889 of 7,889 methods in 59 services have the same id |
| Do the types it writes compile, and say the same? | all of them compile; the ids made from the compiled types are the same 7,889 |
| Are the packed bytes the same? | yes, for every kind of field, full and empty |
| Can Rust talk to it? | yes: calls, errors, sessions and live streams, with `herolib_rpc` |
| Does hand-written code survive a new schema? | yes: that file is never written again |

## What it is not

- **It is research.** No service of Hero runs on it.
- **Blood is pre-alpha** (0.0.29). It changes without looking back, and we met faults in its compiler. See [What Blood Is Like](07_what_blood_is_like.md).
- **It is not faster than Rust.** It answers 60 to 70% as many questions per second as a Rust service. See [How It Was Tested](08_how_it_was_tested.md).

## Only binary RPC

These services have one socket, `rpc_bin.sock`, and nothing else: no HTTP and no JSON-RPC. The service does carry the OpenRPC document of its methods, and hero_router asks for it once. hero_router translates for browsers and for other Heroes. So a service knows nothing of Mycelium, of TLS or of the web, and that is why the library can be this small.
