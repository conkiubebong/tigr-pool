# Limits and expiry

```
Pool(max_size, max_idle=-1, idle_timeout_ns=0, max_lifetime_ns=0, fifo=False)
```

| Setting | Meaning | Special values |
|---|---|---|
| `max_size` | most resources alive at once, counting those being created | 0 = unlimited |
| `max_idle` | most idle resources kept | 0 = keep none, negative = unlimited |
| `idle_timeout_ns` | how long a resource may stay idle | 0 = no limit |
| `max_lifetime_ns` | how long after `register` a resource may be used | 0 = no limit |
| `fifo` | which idle resource is reused first | see [Reuse order](#reuse-order) |

A resource expires as soon as the elapsed time is equal to or greater than the limit.

## When expiry is checked

The pool has no timer. Expiry is checked only when you call it:

| Call | Checks | How you learn which to close |
|---|---|---|
| `checkout` | idle timeout and lifetime of the idle resources it takes | `drain_closed()` |
| `checkin` | lifetime of the returned resource | the answer is `CLOSE` |
| `reap` | idle timeout and lifetime of all idle resources | the returned list |

A checked-out resource is never taken away from you; an exceeded lifetime takes effect when you check it in. Call `reap` periodically so that idle resources do not stay open while nothing is checked out.

## Reuse order

With `fifo=False` (the default) the most recently returned resource is reused first, which lets surplus resources stay idle long enough to time out. With `fifo=True` the longest idle resource is reused first.

```tigr
from pool import Pool

def first_reused(fifo: bool) -> int:
    p = Pool(0, -1, 0, 0, fifo)
    p.checkout(0)
    a: int = p.register(0)
    p.checkout(0)
    b: int = p.register(0)
    p.checkin(a, 1)
    p.checkin(b, 2)
    return p.checkout(3)

def main() -> None:
    print(first_reused(False))    # 2
    print(first_reused(True))     # 1

main()
```

## Idle limit and lifetime

```tigr
from pool import Pool, KEEP, CLOSE

S: int = 1000000000

def main() -> None:
    p = Pool(0, 1, 0, 60 * S)          # keep 1 idle, live at most 60 s
    p.checkout(0)
    a: int = p.register(0)
    p.checkout(0)
    b: int = p.register(0)
    print(p.checkin(a, S) == KEEP)     # True
    print(p.checkin(b, S) == CLOSE)    # True: one is already idle
    print(p.reap(60 * S) == [a])       # True: lifetime reached

main()
```
