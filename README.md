# tigr_pool

Resource and connection pool state machine for Tigr: size limits, idle timeout and max lifetime. The pool decides which resource id to reuse, create or close; your code owns the real resources. Nothing blocks, and time is passed in by the caller. Tested on Windows x64.

## Install

```
daomai install tigr_pool
```

## Quick start

```tigr
from pool import Pool, NEW

def main() -> None:
    p = Pool(2)                  # at most 2 resources
    rid: int = p.checkout(0)     # 0 is the current time in nanoseconds
    if rid == NEW:
        # open the real resource here, then tell the pool
        rid = p.register(0)
    p.checkin(rid, 1)
    print(p.checkout(2) == rid)  # True: the idle resource is reused

main()
```

## Imports

| Import | Gives | Page |
|---|---|---|
| `pool` | `Pool`, `NEW`, `FULL`, `KEEP`, `CLOSE` | [Using the pool](pool/docs/usage.md) |
| `pool` | `ManualClock` | [API reference](pool/docs/api.md#manualclock) |

Full index: [pool/docs/README.md](pool/docs/README.md). Licence: MIT or Apache-2.0.
