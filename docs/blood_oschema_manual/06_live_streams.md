# Live Streams

**A handler says which topic a caller may follow. Whoever has news publishes it on that topic.** Neither of them sees a connection.

```
fn log_stream_job(job_sid: str) -> rpcbin.Follow { rpcbin.Follow { topic: "lines/$job_sid" } }
```

```
rpcbin.Live.publish("lines/$job_sid", "log.line", json)
rpcbin.Live.finish("lines/$job_sid", "log.done", json)
```

The handler is an ordinary method: it knows who asks, and can refuse.

## The rules

They are those of the Rust library.

| | |
|---|---|
| Order | each reader gets the events in the order they were published |
| Kept | the last 256 of each topic, at most 1 MiB. For all topics together 32 MiB |
| After a break | the reader says the id of the last event it had, and gets what came after |
| Too slow, or too long away | `lagged` with how many were missed, and then it goes on |
| After a restart | `lagged` with 0: how many is not known |
| `finish` | the last event goes out, and then the stream ends |
| Back within a minute after the end | the rest and the end still come |
| The same topic again after its end | a new life, with other ids |
| The caller leaves | it closes the connection. That is all |

## Tried with the Rust client

| | |
|---|---|
| 512 streams on one topic, 200 events | all 102,400 events came, each stream in order, in 0.15 s |
| A reader that did not read, 600 events of 20 KB | it got 64, was told that 536 were missed, and went on |
| Stream 513 | `busy`. When the others left, a new one could open |
| A stream without a session, or without its param | refused |

## Two choices

- **A stream method that is *called*** gets status 14 with *is a live stream: open it*. In Rust the call runs the method. But the answer of such a method is a topic, and that is of no use to a caller.
- **The first events wait until the good answer is out.** Without that an event could overtake it.

## Not tried

**A live stream of a Rust service, read from Blood.** The hero_proc that runs here was built before there were streams on this socket, and answers *this service has no live streams*. The Blood client reads the streams of the Blood server, and Rust reads those too. So both sides follow the same protocol, but this one pair was not seen.
