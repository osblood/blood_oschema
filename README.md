# blood_oschema

Makes a Hero service in the language Blood from its oschema. You write the methods; the types, the packing,
the ids, the store, the client and the list of methods are generated. It speaks binary RPC only.

```bash
make            # generate, check and build
make test
make start      # the planner in Blood, under hero_proc; also: stop restart status logs
make help       # everything else
```

It needs Blood 0.0.25 in `~/.local/blood`.

| Folder | What it holds |
|---|---|
| `oschema_generator` | the parser of `.oschema`, and the generator |
| `lib/rpcbin` | the shared library: packing, ids, server, client, sessions, live streams |
| `lib/store` | the rows of a service in SQLite, in the form of the Rust library |
| [lib/command_line](lib/command_line/README.md) | the same commands in every program: `--start`, `--stop`, `--list`, `--status` and more, under hero_proc or in screen |
| `planner` | **the example**: the service hero_planner in Blood |
| `cases` | a schema with every construct, and the bytes that Rust makes of it |
| `services` | the contracts of hero_proc and hero_planner, copied from their repos: copy them again, do not edit them |
| [compatibility_test](compatibility_test/README.md) | Blood and Rust, each way round: the same answers, the same file |
| [integration_test](integration_test/README.md) | the server under hero_proc, with many writers and a `kill -9` |

`gen/` is not in git. `make gen` writes it, after it has built the generator.

## The books

| | |
|---|---|
| [From OSchema to Server](docs/blood_planner_tutorial/01_what_you_get.md) | the tutorial: the planner, step by step |
| [Hero Services in Blood](docs/blood_oschema_manual/01_the_answer.md) | why it is made like this, and what was measured |

`make books` builds both. This is research: no Hero runs on it.
