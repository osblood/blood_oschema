# From OSchema to Server

![The schema gives the declarations, the library gives the rest, you write the methods](images/three_parts.svg)

## The steps

The book *From OSchema to Server* does this with a whole service. In short:

```bash
# 1. write the declarations, and once a file to fill in
oschema gen services/my_service/oschemas my_service my_service my_service

# 2. fill in my_service/<domain>_live.blood

# 3. does it fit?
blood check my_service
```

After step 1 the service already compiles and runs. Each method answers *not made yet* until you write it.

| File | Who writes it | When |
|---|---|---|
| `gen/<domain>_api.blood` | `oschema` | each time the schema changes |
| `gen/<domain>_rows.blood` | `oschema` | the same, for a domain with stored types |
| `gen/all-domains.blood` | `oschema` | each time a domain comes or goes |
| `<domain>_live.blood` | **you** | `oschema` makes it once, when it is not there |
| `<domain>_rules.blood` | **you** | once: what a stored type must obey, beyond the schema |
| `main.blood` | **you** | once: which layers, which name |

## What is generated is small

Only declarations. This is all there is for one method:

```
/// number of entries matching a filter
fn log_count(filter: LogFilter) -> u64 fails { rpcbin.Fault }
```

The code that packs, checks and calls is not in the file. The compiler makes it from the declaration, with `@derive(rpcbin.Wire)` on the types and `@derive(rpcbin.Api)` on the service.

## Why these three parts

There were four ways. We looked at each one.

| Way | Good | Bad |
|---|---|---|
| Generate everything as text | simple to understand | thousands of lines for each service, all alike. A fault in it is in every service |
| A macro that reads the schema, as in Rust | no files | Blood has no such macro: a deriver sees the type it stands on, and cannot read a file |
| Write the types by hand | no tool | they drift from the schema, and nobody sees it |
| **Generate declarations, derive the code, share the rest** | nothing is there twice; you can read what you call | one small tool to run |

The last one is what we made. **Rule: if two services would have the same line, it belongs in the library.**

## Do we need hashes to know what is new?

No. Generating all 59 services takes a few seconds, so there is nothing to skip. The tool makes the text again and compares it with the file. When it is the same, the file is not touched.

One hash does matter, and it is in the protocol: **the method id**. It is made from the name of the method and the shape of what goes in and out. It says exactly which methods changed.

## In the service

A handler is a plain function in a layer:

```
pub layer LogsApi.Memory(all: std.sync.Mutex<Vec<LogEntry>>): LogsApi needs { rpcbin.Caller, rpcbin.Live } {
    fn log_count(filter: LogFilter) -> u64 { ... }

    fn log_delete(filter: LogFilter) -> u32 fails { rpcbin.Fault } {
        rpcbin.Caller.who().require_admin()?
        ...
    }
}
```

- **`rpcbin.Caller.who()`** says who asks. The router was asked already.
- **`fail rpcbin.Fault { .. }`** is an error for the caller. `rpcbin.declared(0, ..)` is the first error of `error: A | B` in the schema.
- **`rpcbin.Live.publish(..)`** tells who follows a stream.

## Calling another service

The same declarations are the client. With `LogsApi.Remote(peer)` instead of your own layer, the same call goes over a socket:

```
provide { LogsApi.Remote(hero_proc) } { LogsApi.log_count(filter)? }
```

## What is in the repo

| Folder | What it is |
|---|---|
| `oschema_generator/` | the parser and the generator, written in Blood |
| `lib/rpcbin/` | the shared library, from the repo `blood_lib`: packing, ids, server, client, sessions, live streams |
| `lib/store/` | the rows of a service in SQLite, from `blood_lib` |
| the repo `blood_planner` | the example service: hero_planner in Blood |
| `cases/` | a schema with every construct, and the bytes that Rust makes of it |

`lib/` and `gen/` are not in Git: `make` brings and makes them.
