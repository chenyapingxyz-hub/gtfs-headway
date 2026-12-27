///|
fn seconds_field(raw : String) -> Int32? {
  if raw.is_empty() {
    return None
  }
  let mut acc = 0
  for c in raw.iter() {
    let digit = c.to_int() - 48
    if digit < 0 || digit > 9 || acc > (2147483647 - digit) / 10 {
      return None
    }
    acc = acc * 10 + digit
  }
  Some(acc)
}

///|
/// Parse one frequencies.txt table. Extra columns are ignored but each
/// record must match its header width. Do not silently repair a feed.
pub fn read_windows(text : String) -> Result[Array[Window], String] {
  let csv = match read_csv(text) {
    Ok(data) => data
    Err(e) => return Err(e)
  }
  if csv.is_empty() {
    return Err("missing frequencies.txt header")
  }
  let header = csv[0]
  let columns : Map[String, Int32] = Map([])
  for idx, name in header.fields {
    if name.is_empty() || columns.contains(name) {
      return Err("line \{header.line}: duplicate or empty column")
    }
    columns[name] = idx
  }
  for required in ["trip_id", "start_time", "end_time", "headway_secs"] {
    if !columns.contains(required) {
      return Err("missing column: \{required}")
    }
  }
  let result : Array[Window] = []
  for i in 1..<csv.length() {
    let rec = csv[i]
    let line = rec.line
    let fields = rec.fields
    if fields.length() != header.fields.length() {
      return Err("line \{line}: column count differs from header")
    }
    let trip = fields[columns["trip_id"]]
    let start = match parse_time(fields[columns["start_time"]]) {
      Ok(t) => t
      Err(e) => return Err("line \{line}: start_time: \{e}")
    }
    let end = match parse_time(fields[columns["end_time"]]) {
      Ok(t) => t
      Err(e) => return Err("line \{line}: end_time: \{e}")
    }
    let gap = match seconds_field(fields[columns["headway_secs"]]) {
      Some(n) => n
      None => return Err("line \{line}: invalid headway_secs integer")
    }
    let flag = match columns.get("exact_times") {
      Some(j) => fields[j]
      None => ""
    }
    match make_window(trip, line, start, end, gap, flag) {
      Ok(w) => result.push(w)
      Err(e) => return Err(e)
    }
  }
  if result.is_empty() {
    return Err("no service windows")
  }
  check_intervals(result)
}
