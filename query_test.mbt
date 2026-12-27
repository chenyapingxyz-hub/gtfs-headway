///|
test "seek honors both half-open boundaries and result cap" {
  let w = @gtfs_headway.make_window("A", 2, 10, 67, 10, "1").unwrap()
  assert_eq(@gtfs_headway.departures_between(w, 0, 777, 2), Ok([10, 20]))
  assert_eq(@gtfs_headway.departures_between(w, 11, 40, 5), Ok([20, 30]))
  assert_eq(@gtfs_headway.departures_between(w, 60, 70, 5), Ok([60]))
  assert_eq(@gtfs_headway.departures_between(w, 61, 70, 5), Ok([]))
  assert_eq(@gtfs_headway.departures_between(w, 60, 60, 5), Ok([]))
  assert_eq(@gtfs_headway.departures_between(w, 10, 66, 0), Ok([]))
  assert_eq(
    @gtfs_headway.departures_between(w, 10, 66, 1001),
    Err("invalid bounds or limit (0..1000)"),
  )
}

///|
test "late query avoids overflow near the last representable second" {
  let w = @gtfs_headway.make_window("L", 5, 0, 2147483647, 2, "1").unwrap()
  assert_eq(
    @gtfs_headway.departures_between(w, 2147483643, 2147483647, 8),
    Ok([2147483644, 2147483646]),
  )
  let far = @gtfs_headway.make_window("L", 5, 1, 2147483647, 2147483647, "1").unwrap()
  assert_eq(@gtfs_headway.departures_between(far, 2, 2147483647, 8), Ok([]))
}

///|
test "frequency queries must not synthesize exact departures" {
  let w = @gtfs_headway.make_window("F", 4, 200, 231, 5, "0").unwrap()
  assert_eq(
    @gtfs_headway.departures_between(w, 0, 500, 1),
    Err("frequency service has no exact departures"),
  )
}
