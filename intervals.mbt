///|
/// One validated service interval. Keep both endpoints for detecting
/// overlaps even when an exact service's last start precedes the end.
#derive(Eq, Debug)
pub struct Window {
  trip : String
  line : Int32
  start : Int32
  end : Int32
  gap : Int32
  service : Service
}

///|
pub fn make_window(
  trip : String,
  line : Int32,
  start : Int32,
  end : Int32,
  gap : Int32,
  flag : String,
) -> Result[Window, String] {
  if trip.trim().is_empty() {
    return Err("line \{line}: empty trip_id")
  }
  match classify(start, end, gap, flag) {
    Err(InvalidWindow) =>
      Err("line \{line}: end_time must be later than start_time")
    Err(InvalidHeadway) => Err("line \{line}: headway_secs must be positive")
    Err(UnknownExactTimes) =>
      Err("line \{line}: exact_times must be 0, 1 or empty")
    Err(AmbiguousExactEnd) =>
      Err("line \{line}: exact end falls on a departure boundary")
    Ok(service) => Ok({ trip, line, start, end, gap, service, })
  }
}

///|
/// Return a sorted copy without changing the caller's source order.
pub fn check_intervals(rows : Array[Window]) -> Result[Array[Window], String] {
  let ordered = rows.copy()
  ordered.sort_by(fn(a, b) {
    let by_id = a.trip.compare(b.trip)
    if by_id != 0 {
      by_id
    } else if a.start != b.start {
      a.start.compare(b.start)
    } else {
      a.line.compare(b.line)
    }
  })
  for i in 1..<ordered.length() {
    let a = ordered[i - 1]
    let b = ordered[i]
    if a.trip == b.trip && a.start == b.start {
      return Err("lines \{a.line}, \{b.line}: duplicate trip_id and start_time")
    }
    if a.trip == b.trip && a.end > b.start {
      return Err(
        "lines \{a.line}, \{b.line}: overlapping windows for the same trip",
      )
    }
  }
  Ok(ordered)
}
