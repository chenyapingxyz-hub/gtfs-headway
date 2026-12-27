///|
test "GTFS column order, quoted identifier, optional flag" {
  let raw = "end_time,trip_id,note,start_time,headway_secs\n24:20:00,\"N,7\",,23:00:00,600"
  let rows = @gtfs_headway.read_windows(raw).unwrap()
  assert_eq(rows[0].trip, "N,7")
  assert_eq(rows[0].service, Frequency(start=82800, end=87600, headway=600))
}

///|
test "header errors are not interpreted as empty service" {
  assert_eq(
    @gtfs_headway.read_windows(""),
    Err("missing frequencies.txt header"),
  )
  assert_eq(
    @gtfs_headway.read_windows("trip_id,trip_id"),
    Err("line 1: duplicate or empty column"),
  )
  assert_eq(
    @gtfs_headway.read_windows("trip_id"),
    Err("missing column: start_time"),
  )
  assert_eq(
    @gtfs_headway.read_windows("trip_id,start_time,end_time,headway_secs"),
    Err("no service windows"),
  )
}

///|
test "bad numbers, missing fields and invalid flag preserve physical lines" {
  let h = "trip_id,start_time,end_time,headway_secs,exact_times\n\n"
  for
    bad in [
      "2147483648", "9876543213210987654321", "-1", "+2", "2.3", "１", " 90", "",
    ] {
    assert_eq(
      @gtfs_headway.read_windows(h + "M,08:20:00,09:20:00," + bad + ",0"),
      Err("line 3: invalid headway_secs integer"),
    )
  }
  assert_eq(
    @gtfs_headway.read_windows(h + "X,,,,5"),
    Err("line 3: start_time: Expected H:MM:SS or HH:MM:SS"),
  )
  assert_eq(
    @gtfs_headway.read_windows(h + "X,08:00:00,09:00:00,400,5"),
    Err("line 3: exact_times must be 0, 1 or empty"),
  )
  assert_eq(
    @gtfs_headway.read_windows(h + "Y,08:00:00"),
    Err("line 3: column count differs from header"),
  )
}
