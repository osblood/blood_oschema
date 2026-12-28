# What Next

**Do not move a service yet.** The planner shows that it can be done. Before a real service there are five pieces, in this order.

| | Piece | Why |
|---|---|---|
| 1 | One call through hero_router to a Blood service, from another Hero | it is the promise all of this rests on, and it was not tried |
| 2 | `export`, `seed`, `apply` and `plan` | a service is filled and moved with them |
| 3 | `ready`, groups, and stopping with care | a service that is managed needs them |
| 4 | Types from another service | one service of ours needs it |
| 5 | A store that is not SQLite | the generated code names a SQL database now |

Made since the first edition: the store for `[rootobject]`, and the checks of a field.

## A question to decide

**There are two parsers of oschema now, one in Rust and one in Blood.** That is the price of having all of it in Blood. When the language changes, both must change.

What guards it is the comparison of all method ids. It takes less than a second. It is not in the repo yet, because it needs a small Rust program. **Advice:** put that program next to the Rust parser in hero_lib_osis, and let the build farm run it. Then a difference is seen on the day it is made.
