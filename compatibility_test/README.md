# Compatibility test

Blood and Rust write the OpenRPC documents of the same schemas, and they must be the same word for word.

```bash
make          # a second, after the Rust checker is built
```

| Schemas | Why |
|---|---|
| `services/hero_proc` | a large real service |
| `cases` | every construct of the language |
| `meta/oschemas` | the constructs that the other two do not have |

`meta/` is the checker, in Rust. It also reads a program that Blood built: `meta_test program FILE services/<name>`.

**A real service against its Rust twin is tested in [blood_planner](https://forge.ourworld.tf/blood_code/blood_planner)**,
with the same calls on both and the files exchanged. Run `make test-compat` there after a change of the generator,
`rpcbin` or `store`. It uses this checker too.
