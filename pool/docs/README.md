# tigr-pool documentation

`pool` keeps the bookkeeping of a resource pool. It tracks which resources exist, which are idle and which are checked out. Resources (connections, buffers, sessions) are identified by integers that the pool hands out; creating, storing and closing them is your job.

- [Using the pool](usage.md): the checkout and checkin cycle, failed creation, broken resources.
- [Limits and expiry](limits-and-expiry.md): maximum size, idle limit, timeouts and reuse order.
- [API reference](api.md): every public name.

## Install

```
daomai install tigr-pool
```

The import name is `pool`. The module has no dependencies.

## Platform support

The tests have been run on Windows x64. Other platforms have not been verified.

## Things to know

- Nothing blocks. When the pool is full, `checkout` returns `FULL` and you decide whether to fail or try again later.
- The pool never reads a clock. All times are integer nanoseconds that you pass in; use one consistent clock.
- The pool has no locking. If several threads share it, guard it yourself.

The behaviour follows the documented behaviour of Go `database/sql` pool settings and of deadpool's FIFO or LIFO reuse; no upstream code is copied.
