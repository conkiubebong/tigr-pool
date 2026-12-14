# API reference

```
from pool import Pool, NEW, FULL, KEEP, CLOSE, ManualClock
```

## Pool

`Pool(max_size: int, max_idle: int = -1, idle_timeout_ns: int = 0, max_lifetime_ns: int = 0, fifo: bool = False)`

See [Limits and expiry](limits-and-expiry.md) for the settings. All times are integer nanoseconds.

| Method | Result |
|---|---|
| `checkout(now_ns: int) -> int` | an idle id (1 or more), now checked out; or `NEW`; or `FULL` |
| `register(now_ns: int) -> int` | the id of the resource you created after `NEW`, already checked out; `ValueError` if no `NEW` is pending |
| `creation_failed() -> None` | frees the slot reserved by `NEW` |
| `checkin(rid: int, now_ns: int, healthy: bool = True) -> int` | `KEEP` or `CLOSE`; `ValueError` if `rid` is not checked out |
| `discard(rid: int) -> None` | forgets an idle or checked-out resource; an unknown id is ignored |
| `reap(now_ns: int) -> list[int]` | retires expired idle resources and returns their ids to close |
| `drain_closed() -> list[int]` | returns, once, the ids retired by `checkout`; you must close them |
| `size() -> int` | resources alive or being created |
| `idle_count() -> int` | idle resources |
| `in_use_count() -> int` | checked-out resources |

## Constants

| Name | Value | Returned by | Meaning |
|---|---|---|---|
| `NEW` | 0 | `checkout` | create a resource, then `register` it |
| `FULL` | -1 | `checkout` | the pool is at capacity |
| `KEEP` | 0 | `checkin` | the resource is now idle |
| `CLOSE` | 1 | `checkin` | close the resource |

`NEW` and `KEEP` are both 0; compare each only with the result of its own method.

## ManualClock

A clock that moves only when told to, for tests. `ManualClock(start_ns: int = 0)` has `now_ns() -> int` and `advance(d_ns: int) -> None`. The pool does not take a clock object: pass it `clock.now_ns()`.

```tigr
from pool import Pool, ManualClock

def main() -> None:
    clock = ManualClock()
    p = Pool(1, -1, 1000)            # 1000 ns idle timeout
    p.checkout(clock.now_ns())
    a: int = p.register(clock.now_ns())
    p.checkin(a, clock.now_ns())
    clock.advance(999)
    print(len(p.reap(clock.now_ns())))    # 0
    clock.advance(1)
    print(p.reap(clock.now_ns()) == [a])  # True

main()
```
