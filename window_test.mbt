///|
test "night shuttle retains the service day" {
  let row = @gtfs_headway.classify(85800, 87660, 600, "1")
  assert_eq(row, Ok(Scheduled(first=85800, last=87600, count=4, headway=600)))
}

///|
test "omitted flag and 0 both preserve uncertainty" {
  let row = @gtfs_headway.classify(28800, 32400, 480, "")
  assert_eq(row, Ok(Frequency(start=28800, end=32400, headway=480)))
  assert_eq(row, @gtfs_headway.classify(28800, 32400, 480, "0"))
}

///|
test "reject zero, negative and unknown inputs" {
  assert_eq(@gtfs_headway.classify(1, 1, 600, ""), Err(InvalidWindow))
  assert_eq(@gtfs_headway.classify(-1, 1, 600, ""), Err(InvalidWindow))
  assert_eq(@gtfs_headway.classify(1, 2, 0, "1"), Err(InvalidHeadway))
  assert_eq(@gtfs_headway.classify(1, 2, -1, "1"), Err(InvalidHeadway))
  assert_eq(@gtfs_headway.classify(1, 2, 30, "2"), Err(UnknownExactTimes))
}

///|
test "strict interpretation of the exact end" {
  assert_eq(
    @gtfs_headway.classify(85800, 88200, 600, "1"),
    Err(AmbiguousExactEnd),
  )
  assert_eq(
    @gtfs_headway.classify(0, 59, 60, "1"),
    Ok(Scheduled(first=0, last=0, count=1, headway=60)),
  )
}

///|
test "result fits even near Int maximum" {
  assert_eq(
    @gtfs_headway.classify(0, 2147483647, 2, "1"),
    Ok(Scheduled(first=0, last=2147483646, count=1073741824, headway=2)),
  )
}

///|
test "all small windows agree with a reference loop" {
  for gap in 1..<31 {
    for span in 1..<127 {
      let mut n = 0
      let mut departure = 0
      while departure < span {
        n = n + 1
        departure = departure + gap
      }
      let actual = @gtfs_headway.classify(0, span, gap, "1")
      if departure == span {
        assert_eq(actual, Err(AmbiguousExactEnd))
      } else {
        assert_eq(
          actual,
          Ok(Scheduled(first=0, last=departure - gap, count=n, headway=gap)),
        )
      }
    }
  }
}
