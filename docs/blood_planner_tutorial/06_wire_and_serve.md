# Wire and Serve

`main.blood` says which layer does the work of which domain, opens the file, and serves. Copy the one of the planner and change the names. It is about 90 lines for 13 domains.

## 1. Name the layers

```
provide {
    planner.todo.TodoRows.Stored,   // made by oschema
    planner.todo.TodoApi.Live,      // yours
} { rpc_dispatch(index, who, params)? }
```

Forget one, and it does not build: the compiler names the one that is missing.

## 2. Open the store

```
provide { sql.sqlite.Open(file, readers: 4), store.Place.Is(NAME, 0) } {
    store.make_tables()?
    planner.todo.open_rows()?
    run(server)
}
```

`open_rows` is generated. It makes the index of the domain, and makes it again when it has to.

## 3. Serve

`rpcbin.serve_until_told(server, bus, watch)` listens on the socket, asks the router who calls, runs your methods, and stops on a signal. `store.keep_on_disk()` runs beside it.

`watch` comes from `rpcbin.stop_signals()`. **Call that before you start any task.** A task that was there before does not know of it, and then a stop breaks off the program and leaves its socket.

## 4. Put it under hero_proc

```bash
hero_proc service add my_service
hero_proc service add-job my_service server --exec "exec /path/to/my_service"
hero_proc service start my_service
```

`make start` does this for the planner.
