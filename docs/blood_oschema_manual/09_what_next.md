# What Next

> **This page is from the end of December 2026.** Since then our apps in Blood were made with it: see [How far it is](01_the_answer.md#how-far-it-is). It is kept for its reasons.

**Do not move a service yet.** The planner shows that it can be done. Before a real service there are four pieces, in this order.

| | Piece | Why |
|---|---|---|
| 1 | One call through hero_router to a Blood service, from another Hero | it is the promise all of this rests on, and it was not tried |
| 2 | `ready`, groups, and stopping with care | a service that is managed needs them |
| 3 | Types from another service | one service of ours needs it |
| 4 | A store that is not SQLite | the generated code names a SQL database now |

Made since the first edition: the store for `[rootobject]`, the checks of a field, and `export`, `seed`, `apply` and `plan`.

## A question to decide

**There are two parsers of oschema now, one in Rust and one in Blood.** That is the price of having all of it in Blood. When the language changes, both must change.

What guards it is the comparison of all method ids. It takes less than a second. It is not in the repo yet, because it needs a small Rust program. **Advice:** put that program next to the Rust parser in hero_lib_osis, and let the build farm run it. Then a difference is seen on the day it is made.
