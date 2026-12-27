///|
#derive(ToJson)
priv struct Observation {
  trip : String
  line : Int32
  start : String
  end : String
  gap : Int32
  exact : Bool
  count : Int32
  times : Array[String]
  truncated : Bool
}

///|
fn problem(message : String) -> String {
  let obj : Json = { "error": message }
  obj.stringify()
}

///|
/// A bounded, all-or-nothing report for file viewers. Offset is in seconds.
/// Only scheduled service has a count. Its preview stops after 12 starts.
pub fn audit(text : String, offset : Int32) -> String {
  if offset < 0 || offset > 86400 {
    return problem("stop offset must be in 0..86400 seconds")
  }
  if text.length() > 1048576 {
    return problem("input exceeds 1048576 code units")
  }
  let parsed = match read_windows(text) {
    Ok(data) => data
    Err(msg) => return problem(msg)
  }
  if parsed.length() > 5000 {
    return problem("preview accepts at most 5000 windows")
  }
  let rows : Array[Observation] = []
  for original in parsed {
    let w = match project(original, offset) {
      Ok(win) => win
      Err(e) => return problem(e)
    }
    let times = []
    let count = match w.service {
      Scheduled(count~, ..) => {
        let starts = departures_between(w, w.start, w.end, 12).unwrap()
        for t in starts {
          times.push(format_time(t).unwrap())
        }
        count
      }
      Frequency(..) => 0
    }
    rows.push({
      trip: w.trip,
      line: w.line,
      start: format_time(w.start).unwrap(),
      end: format_time(w.end).unwrap(),
      gap: w.gap,
      exact: count > 0,
      count,
      times,
      truncated: count > times.length(),
    })
  }
  let obj : Json = { "rows": @json.to_json(rows) }
  obj.stringify()
}
