///|
/// Read a field whose bounds have already been checked by parse_time.
fn clock_digits(value : String, start : Int32, end : Int32) -> Int32? {
  let mut number = 0
  for i in start..<end {
    let digit = value.at(i).to_int() - '0'.to_int()
    if digit < 0 || digit > 9 {
      return None
    }
    number = number * 10 + digit
  }
  Some(number)
}

///|
/// Parse H:MM:SS or HH:MM:SS as seconds from the start of a service day.
/// Hours 24 through 99 retain their day offset, so 24:00:00 follows 23:59:59.
pub fn parse_time(value : String) -> Result[Int32, String] {
  let n = value.length()
  let h = n - 6
  if (h != 1 && h != 2) ||
    value.at(h).to_int() != ':'.to_int() ||
    value.at(h + 3).to_int() != ':'.to_int() {
    return Err("Expected H:MM:SS or HH:MM:SS")
  }
  match
    (
      clock_digits(value, 0, h),
      clock_digits(value, h + 1, h + 3),
      clock_digits(value, h + 4, n),
    ) {
    (Some(hours), Some(minutes), Some(seconds)) => {
      if minutes >= 60 || seconds >= 60 {
        return Err("Minutes and seconds must be in 00..59")
      }
      Ok(hours * 3600 + minutes * 60 + seconds)
    }
    _ => Err("Time fields must use ASCII digits")
  }
}

///|
fn clock_pair(field : Int32) -> String {
  if field < 10 {
    "0\{field}"
  } else {
    field.to_string()
  }
}

///|
/// Format service-day seconds as HH:MM:SS without wrapping at midnight.
pub fn format_time(seconds : Int32) -> Result[String, String] {
  if seconds < 0 || seconds >= 100 * 3600 {
    return Err("Service-day seconds must be in 0..359999")
  }
  let hours = clock_pair(seconds / 3600)
  let minutes = clock_pair(seconds / 60 % 60)
  let rest = clock_pair(seconds % 60)
  Ok("\{hours}:\{minutes}:\{rest}")
}
