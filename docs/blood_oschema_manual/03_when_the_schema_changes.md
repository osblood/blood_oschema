# When the Schema Changes

**Nothing you wrote is lost, because the tool never opens your file again.** It writes in `gen/`, and your methods are not there. What must change in your file is said twice: by the tool, and by the compiler.

## One method changes

We did this with the schema of `logs`: one method new, one with another result, one gone.

```
logs: + log_level is new, add to your layer:
    fn log_level(src: str) -> LogLevel fails { rpcbin.Fault } { rpcbin.not_made("log_level")? }
logs: ~ log_count takes or gives something else now: callers of before get `unknown_method`
logs: - log_tail is gone, take it out of your layer
logs: 9 methods are the same
```

`logs_live.blood` was the same file before and after, byte for byte. Then `blood check`:

| In the schema | What the compiler says | What you do |
|---|---|---|
| a new method | `layer is missing required op log_level` | paste the line the tool gave, and fill it in |
| another type | `expected u32, found u64` on that method | change that method |
| a method gone | `layer op log_tail is not declared` | take it out, or keep the code elsewhere |
| only a comment | nothing | nothing |

**It does not build until your code and the schema agree.** So a method cannot be forgotten, and none stays behind.

## Who called the old one

Only the changed method gets another id. The other nine keep theirs, so programs that were built before go on working for those.

An old caller of the changed method gets status 14, `unknown_method`. It never gets bytes it would read in a wrong way. The specs let the router translate where that is safe (*When Versions Differ* in the book *Hero RPC Mechanism*). The service has no part in that.

## In a build

```bash
oschema check services/my_service/oschemas my_service my_service my_service
```

This writes nothing, and fails when `gen/` is not what the schema says. Put it in the checks of a repo: then nobody can change a schema and forget the rest.

## Should `gen/` be in the repo?

**No.** It follows from the schemas and the generator, and both are in the repo. `make` builds the generator first and then writes `gen/`, so what is compiled always belongs to them.

Each file says which version of `oschema` wrote it. An older generator refuses to write over files of a newer one.

## A domain that goes

Its files are not removed. The tool names the file in `gen/`, and `check` fails until you remove it. Your own file is yours.
