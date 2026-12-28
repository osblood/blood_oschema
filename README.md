# blood_oschema

Makes a Hero service in the language Blood from its oschema. You write the methods; the types, the packing,
the ids, the client and the list of methods are generated. It speaks binary RPC only.

| Folder | What it holds |
|---|---|
| `oschema` | the parser of `.oschema`, and the generator |
| `rpcbin` | the shared library: packing, ids, server, client, sessions, live streams |
| `store` | the rows of a service in SQLite, in the form of the Rust library |
| `logs` | the domain `logs` of hero_proc as a service in Blood |
| `planner` | the service hero_planner in Blood; being written, no tests of its own yet |
| `cases` | a schema with every construct, and the bytes that Rust makes of it |
| `services` | the contracts of hero_proc and hero_planner, copied from their repos |

```bash
blood check
blood test
```

The manual is in [docs/blood_oschema_manual](docs/blood_oschema_manual/01_the_answer.md). This is research: no Hero runs on it.
