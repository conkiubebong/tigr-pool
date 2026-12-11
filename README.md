# tigr-pool

Resource and connection pool as a state machine: the pool decides, the caller owns the real resources.
Idle timeout, maximum lifetime, maximum size, maximum idle, FIFO or LIFO reuse; all times are integer
nanoseconds from a caller-owned clock.

## Example

```python
from pool import Pool, NEW, FULL, CLOSE

p = Pool(4, 2, 30000000000, 600000000000)     # 4 open, keep 2 idle, 30 s idle timeout, 10 min lifetime
c = p.checkout(now_ns)
if c == NEW:
    rid = p.register(now_ns)                  # after you created the connection; or p.creation_failed()
elif c == FULL:
    pass                                      # all busy: fail, or retry later (tigr-retry)
else:
    rid = c                                   # reuse the connection you stored under this id
if p.checkin(rid, now_ns, True) == CLOSE:
    pass                                      # close the connection now
for dead in p.reap(now_ns):                   # call now and then: idle past timeout or lifetime
    pass                                      # close these
```

## Design

No threads or async in Tigr, so nothing blocks: `checkout` answers an id, `NEW` or `FULL`. Semantics follow the
documented behavior of Go `database/sql` (max open/idle, conn max lifetime/idle time) and `deadpool` (FIFO/LIFO);
implemented from those descriptions, no upstream code copied, so there is no differential test against them.

## Tests

`powershell -NoProfile -File tests/run_tests.ps1` runs known answers plus a randomized model check of the invariants
(128,781 checks: size <= max_size, idle <= max_idle, in-use matches the caller, no id reused while held).