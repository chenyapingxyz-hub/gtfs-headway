///|
test "each shift preserves exact starts through midnight" {
  let w = @gtfs_headway.make_window("A", 2, 86340, 86501, 60, "1").unwrap()
  let late = @gtfs_headway.project(w, 75).unwrap()
  assert_eq(@gtfs_headway.format_time(late.start), Ok("24:00:15"))
  assert_eq(
    late.service,
    Scheduled(first=86415, last=86535, count=3, headway=60),
  )
  assert_eq(@gtfs_headway.project(w, 0), Ok(w))
}

///|
test "frequency projection stays in service day and catches both bounds" {
  let w = @gtfs_headway.make_window("B", 9, 359900, 359998, 80, "").unwrap()
  assert_eq(
    @gtfs_headway.project(w, 1).unwrap().service,
    Frequency(start=359901, end=359999, headway=80),
  )
  for n in [-1, 2, 2147483647] {
    assert_eq(
      @gtfs_headway.project(w, n),
      Err("line 9: downstream time outside 00:00:00..99:59:59"),
    )
  }
}
