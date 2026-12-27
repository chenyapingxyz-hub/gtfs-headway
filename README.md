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

This is an initial project for review. The first boundary to test is a single
window with integer times. Planned work includes text parsing with row numbers,
overlap detection by trip, stop offsets and an offline inspection example.
Calendar selection, realtime predictions, timezone conversion and journey
planning are out of scope. Nothing here is a live timetable.

## Background

The reference is the [GTFS Schedule specification](https://gtfs.org/documentation/schedule/reference/#frequenciestxt).
[Wayfarer](https://github.com/2515050242/wayfarer) and
[gtfs-departures](https://github.com/WanderHY/gtfs-departures) are useful
neighbours for static feeds. This project focuses on preserving the difference
between exact and approximate frequency windows. The implementation and sample
data are original. The project is released under the [MIT license](LICENSE).

