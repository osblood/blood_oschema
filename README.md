# blood_oschema

Makes a Hero service in the language Blood from its oschema. You write the methods; the types, the packing,
the ids, the store, the client and the list of methods are generated. It speaks binary RPC only.

```bash
make            # shows all it can do
make check      # what must be good before a push
make test-compat   # Blood and Rust write the same OpenRPC documents
```

It needs Blood 0.0.29 and `blood_lib` beside this repo. `make setup` installs what is missing.

| Folder | What it holds |
|---|---|
| `oschema_generator` | the parser of `.oschema`, and the generator |
| `lib` | not in git: `rpcbin` and `store`, brought from `../blood_lib` by `make libs`. Change them there, never here. It is always the newest of the branch |
| `cases` | a schema with every construct, and the bytes that Rust makes of it |
| `services` | the contract of hero_proc, to test with: copy it again from its repo, do not edit it |
| [compatibility_test](compatibility_test/README.md) | Blood and Rust write the same OpenRPC documents |

`gen/` is not in git. `make gen` writes it, after it has built the generator.

`oschema docs` writes the OpenRPC documents, and `oschema meta` packs all of `services/<name>/` into a program:
schemas, happs and intents, in the same form as in Rust. The rest is in `rpcbin/meta.blood` of `blood_lib`.

`oschema intent` looks at the `intent.otoml` files beside the schemas, and writes nothing. `make install` names the
program `hoschema`:

```bash
hoschema intent status services/my_service/oschemas my_service [domain..]   # fresh, changed, missing or incomplete
hoschema intent check  services/my_service/oschemas my_service              # all that is wrong; ends with 1 on an error
```

The states, the hashes and the rules are those of `lab tools intent`, which also writes the files (`generate`). Not
checked here: whether a `see` that names another service exists, as only this one is read.

**The example is [blood_planner](https://forge.ourworld.tf/blood_code/blood_planner):** the service hero_planner in
Blood, with the tutorial, the comparison with Rust, and the test under hero_proc.

## The books

| | |
|---|---|
| [From OSchema to Server](https://forge.ourworld.tf/blood_code/blood_planner/src/branch/development/docs/blood_planner_tutorial/01_what_you_get.md) | the tutorial, in blood_planner |
| [Hero Services in Blood](docs/blood_oschema_manual/01_the_answer.md) | why it is made like this, and what was measured |

`make books` builds both. It began as research, in December 2026. Our apps in Blood that have a service are made with it now.
