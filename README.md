# gtfs-headway

An early MoonBit experiment for the `frequencies.txt` part of GTFS Schedule.

A shuttle runs every eight minutes between 08:00 and 09:00. Is there really
a bus at 08:16? That depends on the kind of service the operator declared.
When the feed only promises a headway, a journey planner should keep that
interval visible instead of inventing precise departures.

## Reference cases

The fictional services in [fixtures/frequencies.txt](fixtures/frequencies.txt)
illustrate the distinction. Times use seconds since the start of a service day,
so 24:20:00 belongs to the same service day as 23:50:00.

| Trip | Window | How a consumer should read it |
| --- | --- | --- |
| N7 | 23:50–24:21 | Exact starts at 23:50, 24:00, 24:10 and 24:20 |
| A2 | 08:00–09:00 | Every eight minutes, no precise start list |
| A2 | 09:00–10:00 | Every five minutes, the empty flag defaults to frequency service |

## Scope

This is a project seed for review. `classify(start, end, headway, exact_times)`
handles a single pre-parsed window with integer seconds. It returns an exact
service summary, a frequency interval or a typed input error in constant space.
For an exact schedule the end must be strictly after the final departure and
strictly before the next interval boundary. Aligned ends get an explicit
`AmbiguousExactEnd` error rather than an off-by-one timetable.

The CSV fixture describes reference cases, not a working file importer.
Planned work includes text parsing with row numbers,
overlap detection by trip, stop offsets and an offline inspection example.
Calendar selection, realtime predictions, timezone conversion and journey
planning are out of scope. Nothing here is a live timetable.

## Reproduce

With the [MoonBit toolchain](https://www.moonbitlang.com/download) installed,
run these commands from the repository root. No package dependencies are needed.
The JS target also requires Node.js.

```sh
moon check
moon test --target wasm-gc
moon test --target js
moon run cmd/main
```

The example prints an exact four-departure summary for N7 followed by a
frequency interval for A2. The tests compare the constant-time calculation
with explicit enumeration for 3,780 small combinations of gap and duration.

## Background

The reference is the [GTFS Schedule specification](https://gtfs.org/documentation/schedule/reference/#frequenciestxt).
[Wayfarer](https://github.com/2515050242/wayfarer) and
[gtfs-departures](https://github.com/WanderHY/gtfs-departures) are useful
neighbours for static feeds. This project focuses on preserving the difference
between exact and approximate frequency windows. The implementation and sample
data are original. The project is released under the [MIT license](LICENSE).

