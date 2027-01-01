# What It Is

**You describe once what a service can do, and `hoschema` writes the code around it.** That description is called a schema: a short text that says which things there are, and what others can ask. You write what the service does when it is asked. The rest is made for you.

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hoschema` is one of them.

## Why we made it

Think of a service that keeps notes. It has a note, with a text and a date. Others can ask for a note, and change one. You write that down for the service. Then again for each app that calls it, again for the disk, again for the documentation, and again for the agents that may use it. Then you add one field. One of those places is forgotten, and somebody reads the wrong thing.

With a schema it is written down in one place. Our services in Rust worked like this already. The question for this repo was whether it can be done in Blood too. **The answer is yes: the schema gives you everything except what the service does.**

## What it does

You write this:

```
# Where an item is.
Place = {
  x:        f64 # left
  y:        f64 # top
}

canvas_change(req: Change) -> Changed
```

And you get:

| You get | So that |
|---|---|
| the types | a wrong field is found when you build, not when somebody uses it |
| a client | another app calls your service as if it were a function |
| the list of methods, each with an id | a caller with an old schema hears that, and never gets bytes that it reads in a wrong way |
| storage, with methods to get, list, find and delete | you write no code for the disk |
| a file with an empty place for each method | you only fill in what it does |
| documents of the service, in the form OpenRPC | our router makes tools for agents and calls in JSON from it |

After this first step the service already compiles and runs. Each method answers *not made yet* until you write it.

## How it fits together

<!-- mdbooklet:image width="100%" align="center" caption="What you write, what is made for you, and what comes out" -->
![The schema, hoschema, your methods, the libraries and the service](svg/parts.svg)

1. You write the **schema**. `hoschema` reads it and writes the declarations: the types, the client and the list of methods.
2. You write the **methods**, in a file of your own. `hoschema` makes that file once, and never touches it again.
3. Two libraries do what is the same in every service. `rpcbin` packs and sends, and checks who may call. `store` keeps the rows in SQLite.
4. The compiler makes **one program** of all this, with its schema inside.
5. Others call it through the router, `hrouter`. It translates for browsers and for agents.

More in [From OSchema to Server](02_from_oschema_to_server.md).

## What makes it different

- **Little code is made.** Only declarations are written to a file, so you can read what you call. The compiler makes the rest from them.
- **When the schema changes, your work stays.** The compiler names each place that has to follow. It does not build until your code and the schema agree. See [When the Schema Changes](03_when_the_schema_changes.md).
- **Rust and Blood say exactly the same.** We compared the ids of 7,889 methods in 59 services, made by the parser in Rust and by this one. All are the same. So an app in Blood can call a service in Rust, and the other way round.
- **Who may call is in the schema too**, and is checked before the method runs.

Rust does other things better. In our test its service answered more questions: the one in Blood did 60 to 70% as many a second. See [How It Was Tested](08_how_it_was_tested.md). And for a service that the whole world must be able to call, a well-known form such as plain JSON over the web is easier for others.

## How far it is

- **It is in use.** Our apps in Blood that have a service are made with it. It began as research, in December 2026, and the later chapters tell what we found then.
- **Almost all of the language works:** types, errors, rights, live streams and stored types. What does not, such as `any`, is refused with the line and the reason. See [What of OSchema Works](04_the_language.md).
- **Missing:** types that come from the schema of another service.
- **There are two parsers now**, one in Rust and one in Blood. When the language changes, both must change.
- **Blood itself is young**: version 0.0.29, before its first real release. We met faults in its compiler. See [What Blood Is Like](07_what_blood_is_like.md).
- **Not tested:** days of work without a stop, and a machine that loses its power.

## Where to go

| You want to | Read |
|---|---|
| make a service | [From OSchema to Server](02_from_oschema_to_server.md) |
| change one that is there | [When the Schema Changes](03_when_the_schema_changes.md) |
| know what you can write in a schema | [What of OSchema Works](04_the_language.md) |
| know what the server does, and who may call | [The Server](05_the_server.md), [Live Streams](06_live_streams.md) |
| know what we measured and what went wrong | [How It Was Tested](08_how_it_was_tested.md), [What Blood Is Like](07_what_blood_is_like.md) |
| see a real schema, drawn | the last chapter, *The Schema of Logs* |
