///|
/// A first-stop window, expressed in GTFS service-day seconds.
/// Frequency service intentionally has no list of departures.
#derive(Eq, Debug)
pub(all) enum Service {
  Frequency(start~ : Int32, end~ : Int32, headway~ : Int32)
  Scheduled(first~ : Int32, last~ : Int32, count~ : Int32, headway~ : Int32)
}

///|
#derive(Eq, Debug)
pub(all) enum InputError {
  InvalidWindow
  InvalidHeadway
  UnknownExactTimes
  AmbiguousExactEnd
}

///|
/// Classify one pre-parsed row in constant space.
///
/// Strict end rule: for an exact trip, the end is strictly between the
/// final start and the following interval boundary. The check uses a
/// remainder, never a potentially overflowing next-start calculation.
pub fn classify(
  start : Int32,
  end : Int32,
  headway : Int32,
  exact_times : String,
) -> Result[Service, InputError] {
  if start < 0 || end <= start {
    return Err(InvalidWindow)
  }
  if headway <= 0 {
    return Err(InvalidHeadway)
  }
  match exact_times {
    "" | "0" => Ok(Frequency(start~, end~, headway~))
    "1" => {
      let span = end - start
      let tail = span % headway
      if tail == 0 {
        return Err(AmbiguousExactEnd)
      }
      Ok(
        Scheduled(
          first=start,
          last=end - tail,
          count=span / headway + 1,
          headway~,
        ),
      )
    }
    _ => Err(UnknownExactTimes)
  }
}
