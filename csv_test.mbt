///|
test "CSV ignores the leading BOM and counts blank lines between CRLF rows" {
  let text = "\u{FEFF}trip_id,stop_name\r\n\r\nt1,\"Station, West\"\r\nt2,Depot"
  assert_true(
    @gtfs_headway.read_csv(text) ==
    Ok([
      { line: 1, fields: ["trip_id", "stop_name"], },
      { line: 3, fields: ["t1", "Station, West"], },
      { line: 4, fields: ["t2", "Depot"], },
    ]),
  )
}

///|
test "CSV keeps escaped quotes and physical line endings within fields" {
  let text = "\n1,\"North \"\"Bay\"\"\r\n\r\nPlatform\nA\",2\r3,4,5\r\n"
  assert_true(
    @gtfs_headway.read_csv(text) ==
    Ok([
      { line: 2, fields: ["1", "North \"Bay\"\r\n\r\nPlatform\nA", "2"], },
      { line: 6, fields: ["3", "4", "5"], },
    ]),
  )
}

///|
test "CSV distinguishes empty physical lines from empty and whitespace fields" {
  assert_true(@gtfs_headway.read_csv("") == Ok([]))
  assert_true(@gtfs_headway.read_csv("\u{FEFF}\r\n\r\n\n\r") == Ok([]))
  assert_true(
    @gtfs_headway.read_csv("\n\"\"\n,\n  \r\n  a ,\" b \", \nlast,") ==
    Ok([
      { line: 2, fields: [""], },
      { line: 3, fields: ["", ""], },
      { line: 4, fields: ["  "], },
      { line: 5, fields: ["  a ", " b ", " "], },
      { line: 6, fields: ["last", ""], },
    ]),
  )
  assert_true(
    @gtfs_headway.read_csv("end, ") == Ok([{ line: 1, fields: ["end", " "], }]),
  )
}

///|
test "CSV preserves non-ASCII characters, internal BOM and a final escaped quote" {
  let text = "\u{FEFF}a,\u{1F68C}\u{FEFF},\"say \"\"hi\"\"\""
  assert_true(
    @gtfs_headway.read_csv(text) ==
    Ok([{ line: 1, fields: ["a", "\u{1F68C}\u{FEFF}", "say \"hi\""], }]),
  )
}

///|
test "CSV reports the physical line of a stray quote or text after a quote" {
  assert_true(
    @gtfs_headway.read_csv("id,name\r\n\r\n1,bad\"data") ==
    Err("line 3: quote inside an unquoted field"),
  )
  assert_true(
    @gtfs_headway.read_csv("id,name\n1,\"A\r\nB\"x") ==
    Err("line 3: unexpected character after closing quote"),
  )
}

///|
test "CSV identifies the opening and final lines of an unterminated field" {
  assert_true(
    @gtfs_headway.read_csv("\"x\r\ny\",\"open\r\nline\n") ==
    Err("line 2: unclosed quoted field at end of input (line 4)"),
  )
  assert_true(
    @gtfs_headway.read_csv("\"\"\"") ==
    Err("line 1: unclosed quoted field at end of input (line 1)"),
  )
}
