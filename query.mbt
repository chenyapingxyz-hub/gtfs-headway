///|
/// Seek directly to the first start in [lo, hi). No more than 1,000
/// departures can be returned per query, even for very long windows.
pub fn departures_between(
  w : Window,
  lo : Int32,
  hi : Int32,
  limit : Int32,
) -> Result[Array[Int32], String] {
  if lo < 0 || hi < lo || limit < 0 || limit > 1000 {
    return Err("invalid bounds or limit (0..1000)")
  }
  match w.service {
    Frequency(..) => return Err("frequency service has no exact departures")
    Scheduled(..) => ()
  }
  let times = []
  let first = if lo > w.start { lo } else { w.start }
  let until = if hi < w.end { hi } else { w.end }
  if first >= until {
    return Ok(times)
  }
  let rem = (first - w.start) % w.gap
  let wait = if rem == 0 { 0 } else { w.gap - rem }
  if wait >= until - first {
    return Ok(times)
  }
  let mut t = first + wait
  while times.length() < limit {
    times.push(t)
    if w.gap >= until - t {
      break
    }
    t += w.gap
  }
  Ok(times)
}
