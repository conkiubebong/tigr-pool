# Using the pool

## The cycle

1. `checkout(now)` returns one of three things:
   - an id of 1 or more: an idle resource, now checked out to you;
   - `NEW`: create a resource, then call `register(now)` to get its id (or `creation_failed()` if that did not work);
   - `FULL`: the pool is at `max_size`.
2. Close the resources listed by `drain_closed()`. These are idle resources that `checkout` found expired.
3. Use the resource.
4. `checkin(rid, now, healthy)` returns `KEEP` (it is now idle) or `CLOSE` (close it now).
5. From time to time, `reap(now)` returns expired idle ids for you to close.

This program keeps the real resources (here just strings) in a dictionary keyed by the pool id.

```tigr
from pool import Pool, NEW, FULL, CLOSE

S: int = 1000000000
conns: dict[int, str] = {}

def close(rid: int) -> None:
    print("close " + conns[rid])
    del conns[rid]

def acquire(p: Pool, now: int) -> int:
    rid: int = p.checkout(now)
    for old in p.drain_closed():
        close(old)
    if rid == NEW:
        rid = p.register(now)
        conns[rid] = "conn-" + str(rid)
    return rid

def release(p: Pool, rid: int, now: int, healthy: bool) -> None:
    if p.checkin(rid, now, healthy) == CLOSE:
        close(rid)

def main() -> None:
    p = Pool(2, 2, 30 * S)
    a: int = acquire(p, 0)
    b: int = acquire(p, 0)
    print(acquire(p, 0) == FULL)        # True
    release(p, a, S, True)
    release(p, b, S, False)             # close conn-2
    print(acquire(p, 2 * S) == a)       # True: reused
    release(p, a, 3 * S, True)
    for rid in p.reap(40 * S):          # close conn-1
        close(rid)
    print(p.size())                     # 0

main()
```

## When creation fails

A `NEW` answer reserves a slot, so it counts towards `size()` and `max_size`. If you cannot create the resource, give the slot back.

```tigr
from pool import Pool, NEW, FULL

def main() -> None:
    p = Pool(1)
    print(p.checkout(0) == NEW)     # True
    print(p.checkout(0) == FULL)    # True: the slot is reserved
    p.creation_failed()
    print(p.size())                 # 0
    print(p.checkout(0) == NEW)     # True

main()
```

## Broken resources

- Pass `healthy=False` to `checkin`: the answer is `CLOSE`.
- Call `discard(rid)` for a resource that is already gone, whether it is idle or checked out. The pool forgets it and does not report it again.

`checkin` raises `ValueError` for an id that is not checked out (including a second checkin of the same id). `register` raises `ValueError` if no `NEW` answer is waiting.
