# tigr-pool

Generic resource pool state machine for Tigr: manages idle timeout, max lifetime and size limits. The caller owns the real resources (connections, buffers, sessions); the pool tracks which are idle and which are in use. Nothing blocks.

## Install

```
daomai install tigr-pool
```

## Quick start

```tigr
import pool

# Create a pool: max 10 open, keep up to 5 idle, 30 s idle timeout
p = pool.Pool(max_size=10, max_idle=5, idle_timeout_ns=30_000_000_000)

now = get_now_ns()  # your monotonic clock in nanoseconds

# Borrow a resource
rid = p.checkout(now)
if rid == pool.NEW:
    # Create the actual resource (e.g. open a TCP connection)
    conn = open_connection()
    rid = p.register(now)
elif rid == pool.FULL:
    print("pool exhausted")
else:
    conn = get_connection(rid)   # retrieve your stored resource by id

# ... use conn ...

# Return it
action = p.checkin(rid, now, healthy=True)
if action == pool.CLOSE:
    conn.close()   # pool said to close it (expired or over max_idle)
# else: pool.KEEP — it is now idle

# Periodic reaping (call from a timer loop)
dead = p.reap(now)
for rid in dead:
    close_connection(rid)
```

## API

### `Pool(max_size: int, max_idle: int = -1, idle_timeout_ns: int = 0, max_lifetime_ns: int = 0, fifo: bool = False)`
Create a pool. `max_size=0` means unlimited. `max_idle=-1` means unlimited idle. Times are nanoseconds; 0 means never expire.

### `Pool.checkout(now_ns: int) -> int`
Borrow an idle resource id (`>= 1`), or `NEW` (0: create one, then call `register`), or `FULL` (-1: pool is full).

### `Pool.register(now_ns: int) -> int`
Called after successfully creating a resource promised by `checkout`. Returns its id.

### `Pool.creation_failed() -> None`
Called when creating the resource promised by `checkout` failed. Frees the reserved slot.

### `Pool.checkin(rid: int, now_ns: int, healthy: bool = True) -> int`
Return a resource. Returns `CLOSE` (1: caller must close it) or `KEEP` (0: now idle).

### `Pool.discard(rid: int) -> None`
Forget a resource that was closed externally or is broken.

### `Pool.reap(now_ns: int) -> list[int]`
Retire idle resources past their idle timeout or max lifetime. Returns their ids to close.

### `Pool.drain_closed() -> list[int]`
Return ids retired by `checkout` since the last call; the caller must close them.

### `Pool.size() -> int`
Resources alive or being created.

### `Pool.idle_count() -> int`
Currently idle resources.

### `Pool.in_use_count() -> int`
Currently checked-out resources.

### `NEW`
Constant 0: return value of `checkout` when a new resource must be created.

### `FULL`
Constant -1: return value of `checkout` when the pool is at capacity.

### `KEEP`
Constant 0: return value of `checkin` when the resource is now idle.

### `CLOSE`
Constant 1: return value of `checkin` when the resource must be closed by the caller.

### `ManualClock`
A test helper that provides a manually-advanced nanosecond clock.

## Platform support

| Platform | Status |
|----------|--------|
| Windows x64 | ✅ |
| Linux x64 | ❌ |
| Android ARM64 | ❌ |

## License
MIT or Apache-2.0 — see LICENSE files.
