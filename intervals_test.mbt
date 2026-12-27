///|
fn at(id : String, n : Int32, a : Int32, b : Int32) -> @gtfs_headway.Window {
  @gtfs_headway.make_window(id, n, a, b, 300, "0").unwrap()
}

///|
test "adjacent intervals and separate trips can coexist" {
  let src = [at("N", 4, 600, 900), at("A", 2, 0, 1200), at("N", 3, 0, 600)]
  let sorted = @gtfs_headway.check_intervals(src).unwrap()
  assert_eq(sorted.map(fn(w) { w.line }), [2, 3, 4])
  assert_eq(src.map(fn(w) { w.line }), [4, 2, 3])
  assert_eq(@gtfs_headway.check_intervals([]), Ok([]))
}

///|
test "same key flags duplicates and source lines" {
  assert_eq(
    @gtfs_headway.check_intervals([at("N", 6, 0, 900), at("N", 3, 0, 10)]),
    Err("lines 3, 6: duplicate trip_id and start_time"),
  )
}

///|
test "last start does not shorten the exact window" {
  let exact = @gtfs_headway.make_window("N", 2, 0, 305, 300, "1").unwrap()
  assert_eq(
    @gtfs_headway.check_intervals([exact, at("N", 4, 302, 900)]),
    Err("lines 2, 4: overlapping windows for the same trip"),
  )
}

///|
test "reject blank identifiers" {
  assert_eq(
    @gtfs_headway.make_window("  ", 8, 0, 305, 300, "1"),
    Err("line 8: empty trip_id"),
  )
}
