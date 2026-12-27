///|
/// Shift a first-stop window to a downstream stop in service-day seconds.
/// The trip ID and source line stay attached to the projected window.
pub fn project(w : Window, offset : Int32) -> Result[Window, String] {
  if offset < 0 || offset > 359999 || w.end > 359999 - offset {
    return Err("line \{w.line}: downstream time outside 00:00:00..99:59:59")
  }
  let flag = match w.service {
    Frequency(..) => "0"
    Scheduled(..) => "1"
  }
  make_window(w.trip, w.line, w.start + offset, w.end + offset, w.gap, flag)
}
