# What of OSchema Works

The parser was held next to the Rust one on all services of Hero, and on a schema made for this with every construct in it.

## Types

| In the schema | In Blood |
|---|---|
| `bool`, `u8` to `u64`, `i8` to `i64`, `f32`, `f64`, `str` | the same |
| `otime`, `obin` | `rpcbin.Time`, `rpcbin.Bin` |
| `ocur` | `(str, i64)` |
| `oaddress` | `rpcbin.Address` |
| `olocation`, `sid` | `str` |
| `"a" \| "b"` | an enum. A word that Blood uses itself is written as `r#word` |
| `[T]`, `{str: T}` | `Vec<T>`, `Map<str, T>` |
| `a?: T` | `Option<T>` |
| `a: T = 8080` | the field with that value |
| an object inside an object | a type of its own, with a name made from both |
| a type that holds itself | works, with a `Box` where it must |
| `money:Money` | the type of the other domain |

## Methods

| In the schema | |
|---|---|
| no input, one value, one object, a list | works. More than one value is refused, as in Rust |
| `error: A \| B` | codes -32000, -32001, and they count in the id |
| `@auth(public)`, `@auth(trusted)`, `@auth("name")` | checked before the method runs. See [The Server](05_the_server.md) |
| `auth: enforced` | a method without `@auth` is refused |
| `@sse(...)` | a live stream |
| `@readonly` | read, and not used |

## Stored types

`# Note [rootobject]` gives all the methods it gives in Rust: `_get`, `_set`, `_delete`, `_list`, `_list_full`, `_exists`, `_find`, `_page`, `_page_full`, `_search`, and `export`, `seed`, `apply` and `plan` for the domain. Their ids and shapes are the same.

**But only their declarations.** There is no store behind them: you write these methods yourself. A shared store, as OSIS is for Rust, is the largest piece that is missing.

## Stricter than Rust

- A field that is there twice is refused.
- `auth: enforced` without `@auth` is refused by the parser. In Rust the macro does that.

## Refused, with the line and the reason

| | Why |
|---|---|
| `any` | it has no form on the wire |
| a choice between types that are not words | not made. No service of ours uses it in a method |
| a fixed list of numbers | not made. It does not compile in Rust either |
| a tuple of more than two | not made |

## Not there yet

| | |
|---|---|
| **A type of another service** | hero_build_orchestration takes types from two other repos. Rust finds them through settings of the build. Here it is refused |
| **`@nonblank`, `@min_length`, `@min_items`, `@unique`, `@ref`** | read, and not checked. Your method must do it |
| **`@index`** | only means something with a store |
| **Types for events** | the protocol has them. The schema language only takes names, in Rust too |
| **`intent.otoml`** | not read. The router uses it, not the service |

One more schema could not be read, by neither parser: `vfs` in hero_lib_osis has a fault on line 32.
