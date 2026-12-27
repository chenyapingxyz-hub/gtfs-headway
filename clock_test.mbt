///|
test "short hours normalize to two digits" {
  for
    (input, seconds, canonical) in [
      ("0:00:00", 0, "00:00:00"),
      ("1:02:03", 3723, "01:02:03"),
      ("9:59:59", 35999, "09:59:59"),
      ("10:00:00", 36000, "10:00:00"),
    ] {
    assert_eq(@gtfs_headway.parse_time(input), Ok(seconds))
    assert_eq(@gtfs_headway.format_time(seconds), Ok(canonical))
  }
}

///|
test "midnight and later days keep increasing" {
  for
    (text, seconds) in [
      ("23:59:59", 86399),
      ("24:00:00", 86400),
      ("24:00:01", 86401),
      ("25:07:09", 90429),
      ("48:00:00", 172800),
      ("99:59:59", 359999),
    ] {
    assert_eq(@gtfs_headway.parse_time(text), Ok(seconds))
    assert_eq(@gtfs_headway.format_time(seconds), Ok(text))
  }
}

///|
test "reject wrong widths, separators and values outside the clock" {
  for
    text in [
      "", ":00:00", "08:00", "8:0:00", "8:00:0", "08:0:00", "08:00:0", "000:00:00",
      "100:00:00", "12-34:56", "12:34.56", "12:34:56.0", "1:60:00", "01:00:60", "99:99:99",
    ] {
    assert_true(@gtfs_headway.parse_time(text) is Err(_), msg=text)
  }
  for seconds in [-2147483648, -1, 360000, 2147483647] {
    assert_true(@gtfs_headway.format_time(seconds) is Err(_))
  }
}

///|
test "reject padding, signs and lookalike characters" {
  for
    text in [
      " 1:02:03", "1:02:03 ", "01:02:03\n", "1:\t2:03", "-1:02:03", "+1:02:03", "01:-1:03",
      "01:02:+1", "A1:02:03", "01:0A:03", "01:02:0A", "０1:02:03", "01:٠2:03",
      "01:02:０3", "01：02:03", "01:02：03",
    ] {
    assert_true(@gtfs_headway.parse_time(text) is Err(_), msg=text)
  }
}

///|
test "every representable second round trips through canonical text" {
  for seconds in 0..<360000 {
    match @gtfs_headway.format_time(seconds) {
      Ok(text) => {
        assert_eq(text.length(), 8)
        assert_eq(@gtfs_headway.parse_time(text), Ok(seconds))
      }
      Err(reason) => fail("Could not format \{seconds}: \{reason}")
    }
  }
}
