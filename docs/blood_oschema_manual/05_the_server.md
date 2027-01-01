# The Server

![One loop watches, workers answer, other workers send the streams](images/one_server.svg)

**An open connection costs no thread.** One loop watches all that are quiet. When one says something, a worker reads it, answers, and gives it back. Live streams have their own workers, so a slow reader never holds up a call.

## Only binary RPC

These services have one socket, `rpc_bin.sock`, and nothing else: no HTTP and no JSON-RPC. The service does carry the OpenRPC document of its methods, and hero_router asks for it once. hero_router translates for browsers and for other Heroes. So a service knows nothing of Mycelium, of TLS or of the web, and that is why the library can be this small.

## What it does

| | |
|---|---|
| INFO, META, CALL, STREAM_OPEN | who it is, what it carries (its schemas and screens), a call, and a live stream. Any other kind closes the connection |
| Connections | 1,024. The next one is closed at once |
| Calls at the same time | 32, can be set. A service can keep some of these places free for methods that never wait for another app (`reserve`, `long`) |
| Live streams | 512. The next one gets `busy` |
| A call | at most 64 MiB on this socket, checked before memory is taken. One from another Hero: at most 2 MiB |
| An answer | at most 64 MiB |
| A quiet connection | closed after 60 seconds. One that stops in the middle of a message too |
| Stop (SIGTERM) | the socket is removed |
| Killed | the socket stays behind. The next start sees that nobody answers there, and takes it |
| Started twice | the second one says *Address already in use*, and stops |

## Who may call

1. **The method first.** An unknown id gets status 14.
2. **Then who asks.** The router is asked who is behind the session, and the answer is kept for 30 seconds. No answer is a no.
3. **Then what the schema says.**
4. **Then the params are read.** A stranger learns nothing from them.

| `@auth` | Who |
|---|---|
| nothing | everybody with a session |
| `public` | everybody, without a session too |
| `trusted` | this Hero itself |
| `"some.name"` | an admin, or this Hero itself |

Two things to know:

- **This is stricter than Rust.** There the check runs by itself only for live streams, and for calls the service does it. Here it always runs.
- **Groups are not asked.** The router can say whether somebody is in a group (`session_in_group`), and this server does not use that yet. So a named right only works for admins.

## What a service gets for it

```
let server = rpcbin.Server {
    path: rpcbin.socket_of(NAME), router: rpcbin.router(),
    service: NAME, version: "0.1.0", methods: rpc_methods(NAME),
}
```

The name counts in every method id. A service that runs under another name has other ids.

## Not there yet

- **`ready` is always true.** A service cannot say yet that it is starting, or why it does not work.
- **The number of a call (`seq`) is read and not used.** Doing a call never twice is the work of the router.
- **A call that runs when the service stops** is broken off.
- **It logs only its start and its stop**, and why it could not start. A fault of the network ends that connection, and nobody hears why.

The server itself knows nothing of hero_proc. The library `command_line` starts a service there, with `--start`, and the manifest is `services/<name>/service.otoml`. This page was held against the code on 1 January 2027.
