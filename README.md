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

The experimental API now also reads one UTF-8 table, checks each row and
projects service to a downstream stop. Calendar selection, trip references
in other files, timezone conversion, realtime data and journey planning are
outside this prototype. Passing these checks only covers the rules below.

| API | Contract |
| --- | --- |
| `parse_time`, `format_time` | Service hours 0–99. Minutes and seconds require two ASCII digits. |
| `read_windows(text)` | Required columns are trip_id, start_time, end_time and headway_secs. exact_times is optional. Extra columns are allowed. |
| `check_intervals(rows)` | Return a copy sorted by trip and start. Repeated keys and overlaps identify both source lines. Adjacent intervals are legal. |
| `departures_between(w, lo, hi, limit)` | Half-open query, up to 1,000 starts per call. Seeking skips unrelated departures in constant time. Frequency service returns an error. |
| `project(w, seconds)` | Apply a nonnegative offset. Reject results beyond 99:59:59. |
| `audit(text, seconds)` | JSON containing either rows or an error. The preview includes up to twelve exact departures per row and a truncation flag. |

CSV decoding supports a leading BOM, quoted fields, escaped double quotes and
mixed CR, LF or CRLF endings. Blank physical lines outside fields are ignored.
The reader checks column names and widths. The first invalid record stops
the report. Quoted multiline fields are parsed to preserve source locations,
even for files needing additional GTFS conformance checks.

An empty or zero exact_times field marks frequency service. A JSON count of
zero in that case means that no exact starts are enumerated. It says nothing
about how many vehicles will run. On exact rows the count covers the entire
window. All offsets and headways use integer seconds.

## Reproduce

With the [MoonBit toolchain](https://www.moonbitlang.com/download) installed,
run these commands from the repository root. No package dependencies are needed.
The JS target also requires Node.js.

```sh
moon check
moon test --target wasm-gc
moon test --target js
moon run cmd/main
moon build --release --target js cmd/web
node tools/check-bridge.mjs
node tools/inspect.mjs fixtures/frequencies.txt 600
node tools/pack.mjs
```

The example prints an exact four-departure summary for N7 followed by a
frequency interval for A2. The tests compare the constant-time calculation
with explicit enumeration for 3,780 small combinations of gap and duration.
The bridge checks include a quoted Unicode identifier, a midnight crossing,
oversize inputs and malformed offsets. Tested with MoonBit CLI 0.1.20261218.

Open `_build/headway.html` in a browser. Select **Try an overlap** to see the
conflicting line numbers, then **Restore sample** and set the offset to 600.
N7 should start at 24:00:00 and end at 24:31:00. Its last departure is 24:30:00.
**Save JSON** exports the current report. The page has no external assets,
network requests or storage. Input files stay on the local machine.

Both viewers accept at most 1 MiB, 5,000 windows and an offset of 0–86,400
seconds. The CLI exits with 0 on success, 1 on validation errors and 2 on
usage or file errors. Direct callers of `audit` have a 1,048,576 UTF-16
code unit limit instead of the viewers' UTF-8 byte limit.

## Background

The reference is the [GTFS Schedule specification](https://gtfs.org/documentation/schedule/reference/#frequenciestxt).
[Wayfarer](https://github.com/2515050242/wayfarer) and
[gtfs-departures](https://github.com/WanderHY/gtfs-departures) are useful
neighbours for static feeds. This project focuses on preserving the difference
between exact and approximate frequency windows. The implementation and sample
data are original. The project is released under the [MIT license](LICENSE).

