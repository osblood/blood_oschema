# blood_oschema

Makes a Hero service in the language Blood from its oschema. You write the methods; the types, the packing,
the ids, the store, the client and the list of methods are generated. It speaks binary RPC only.

```bash
make            # shows all it can do
make check      # what must be good before a push
make run        # the planner as blood_planner, under hero_proc; also: stop restart status logs
make memory     # how much memory it uses
```

It needs Blood 0.0.25 and `blood_lib` beside this repo. `make setup` installs what is missing.

| Folder | What it holds |
|---|---|
| `oschema_generator` | the parser of `.oschema`, and the generator |
| `lib` | not in git: `rpcbin` and `store`, brought from `../blood_lib` by `make libs`. Change them there, never here. `lib.rev` says which commit |
| `planner` | **the example**: the service hero_planner in Blood |
| `cases` | a schema with every construct, and the bytes that Rust makes of it |
| `services` | the contracts of hero_proc and hero_planner, copied from their repos: copy them again, do not edit them |
| [compatibility_test](compatibility_test/README.md) | Blood and Rust, each way round: the same answers, the same file |
| [integration_test](integration_test/README.md) | the server under hero_proc, with many writers and a `kill -9` |

`gen/` is not in git. `make gen` writes it, after it has built the generator.

All of `services/hero_planner` is also in the program: schemas, happs and intents, in the same form as in Rust.
`blood_planner --meta` shows the files, and hero_router asks the service itself what it can do. `oschema docs`
writes the OpenRPC documents and `oschema meta` packs; the rest is in `rpcbin/meta.blood` of `blood_lib`.

## The books

| | |
|---|---|
| [From OSchema to Server](docs/blood_planner_tutorial/01_what_you_get.md) | the tutorial: the planner, step by step |
| [Hero Services in Blood](docs/blood_oschema_manual/01_the_answer.md) | why it is made like this, and what was measured |

`make books` builds both. This is research: no Hero runs on it.
