# Work on several processors: `use std/lane`

A program in Lume has one line of execution. What runs beside it is a process, which shares with it the memory they agreed on. `std/lane` makes
this short: places of any size that change hands without a copy, and a compiler that does not let two sides hold one place.

```lume
use std/lane

let l = lane_open({lane_options(8294400) with out: 2000000}, fn(job, a, b) => encode(a, b, job))

fn one(l, n) =
    let s = lane_slot(l) in                    ## a free place: this program's
    let z = capture(lane_in(l, s)) in          ## a picture is written in it
    let y = lane_send(l, own s, n) in          ## the worker's from here on; this program goes on at once
    let d = lane_next(l, 10) in                ## what is ready, waiting at most 10 ms
    let m = (if d.k >= 0 and d.ok == 1 then give(lane_out(l, d), d.r) else 0) in
    lane_free(l, own d)                        ## the place is free again
```

- `LaneSlot` is a `resource type`. Using `s` after `lane_send(l, own s, n)` is `[O0001]`; a path on which a place is neither sent nor freed is
  `[O0004]`. Both are found by the compiler.
- `lane_slot` answers a slot with `k` -1 when every place is in use: leave the picture out, or wait with `lane_next`.
- `workers: 2` (or more) for a stage that is slower than the others; the results then come in the order in which they are ready, each with
  its `job`.
- A worker that fails (a failed check, an index outside a list) ends alone: its places come back with `ok` 0 and another worker is there.
- `lane_all([fn() => text, ..])` runs computations at the same time and gives their texts, `{ok, v}`, in order.
- The worker has a copy of what the program held when the lane was opened. Open lanes first, before windows, devices and connections, and
  keep them: opening costs a fork, sending a few microseconds.

`examples/parallel/capture_encode.src` has a capture, two workers and the measure. Measured on four processors: 20 pictures of 8 MB in 2.4 s one after the
other and 1.1 s with the lane, on Linux and on Windows; two equal computations one after the other and at the same time in 1601 and 822 ms on Linux,
1859 and 1007 ms on Windows. `lane_all` starts a process for each computation, 50 to 100 ms on Windows: for short work keep a lane open instead.

`par` is for one picture cut into parts: the same function on n workers over shared buffers, and the program waits for all of them.
