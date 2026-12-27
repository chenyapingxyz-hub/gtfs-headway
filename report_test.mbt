///|
test "report distinguishes service types, escapes identifiers and shifts times" {
  let csv = "trip_id,start_time,end_time,headway_secs,exact_times\n\"A,\"\"\",23:59:00,24:00:01,60,1\nB,24:00:00,24:30:00,600,"
  let result = @gtfs_headway.audit(csv, 60)
  for
    part in [
      "\"trip\":\"A,\\\"\"", "\"times\":[\"24:00:00\",\"24:01:00\"]", "\"exact\":false",
      "\"times\":[]", "\"count\":0", "\"line\":3",
    ] {
    assert_true(result.contains(part))
  }
}

///|
test "large exact windows have a bounded preview" {
  let csv = "trip_id,start_time,end_time,headway_secs,exact_times\nA,0:00:00,99:59:59,2,1"
  let result = @gtfs_headway.audit(csv, 0)
  assert_true(result.contains("\"count\":180000"))
  assert_true(result.contains("\"truncated\":true"))
  assert_true(result.contains("00:00:22"))
  assert_false(result.contains("00:00:24"))
  assert_true(@gtfs_headway.audit(csv, 1).contains("line 2"))
}

///|
test "reports return one error without partial data" {
  assert_eq(
    @gtfs_headway.audit("", 0),
    "{\"error\":\"missing frequencies.txt header\"}",
  )
  assert_true(@gtfs_headway.audit("", 86401).contains("stop offset"))
  assert_true(@gtfs_headway.audit("", -1).contains("stop offset"))
}
