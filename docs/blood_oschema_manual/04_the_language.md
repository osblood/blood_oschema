# What of OSchema Works

The parser was held next to the Rust one on all services of Hero, and on a schema made for this with every construct in it.

## Types

| In the schema | In Blood |
|---|---|
| `bool`, `u8` to `u64`, `i8` to `i64`, `f32`, `f64`, `str` | the same |
| `otime`, `obin` | `rpcbin.Time`, `rpcbin.Bin` |
| `ocur` | `(str, u64)`; in the text of a row `["usd", 1250000]` |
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

**They work without a line of yours.** The library `store` keeps them in SQLite, in the form of the Rust library. `export` writes the rows of the domain to a folder, one OTOML file for each, with the same text as Rust writes. `seed` adds what is in a folder, `apply` makes the rows what the folder says, and `plan` only counts what `apply` would change. They read and write files, so `main` needs `std.sys.Fs` and `std.sys.Stdio` around the rows. An export is only for a caller of this Hero itself. Translations in a file are not stored.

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

## On a stored type

| | |
|---|---|
| **`@nonblank`, `@min_length`, `@min_items`, `@unique`, `@ref`** | checked at each write by the store. On a type that is not stored your method must do it |
| **`ocur`, `olocation`** | the store keeps the currency code in small letters and refuses a wrong one; a place is kept to six decimals, and `(0,0,0)` when it cannot be read |
| **`@index`** | a column in the index of the store; without it a filter on the field is refused |

## Not there yet

| | |
|---|---|
| **A type of another service** | hero_build_master takes types from two other repos. Rust finds them through settings of the build. Here it is refused |
| **Types for events** | the protocol has them. The schema language only takes names, in Rust too |
| **`sentences.otoml`** | not used. It is for hero_reflex, which finds the domain with it |

One more schema could not be read, by neither parser: `vfs` in hero_lib_osis has a fault on line 32.
