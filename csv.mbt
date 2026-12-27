///|
/// A logical CSV row. The line number is its one-based physical start line.
#derive(Eq, Debug)
pub(all) struct CsvRow {
  line : Int32
  fields : Array[String]
}

///|
priv enum CsvFieldState {
  Start
  Plain
  Quoted(Int32)
  AfterQuote(Int32)
}

///|
/// Decode comma-separated records without trimming or interpreting any field.
/// A UTF-8 BOM decoded as the first character is ignored. Empty physical lines
/// outside quotes are skipped. CR, LF, and CRLF inside quoted fields are kept
/// exactly, but each sequence advances the physical line number only once.
/// A closing quote must be followed by a comma, a line ending, or end of file.
pub fn read_csv(text : String) -> Result[Array[CsvRow], String] {
  let rows : Array[CsvRow] = []
  let mut fields : Array[String] = []
  let field = StringBuilder()
  let mut state : CsvFieldState = Start
  let mut line = 1
  let mut row_line = 1
  let mut first = true
  let mut previous_cr = false
  for ch in text.iter() {
    if first {
      first = false
      if ch == '\u{FEFF}' {
        continue
      }
    }
    let crlf_tail = previous_cr && ch == '\n'
    previous_cr = ch == '\r'
    if ch == '\r' || ch == '\n' {
      match state {
        Quoted(_) => field.write_char(ch)
        _ => {
          // Even a single comma or a quoted empty string makes a real row.
          if !fields.is_empty() || !(state is Start) {
            fields.push(field.to_string())
            rows.push({ line: row_line, fields, })
            fields = []
            field.reset()
          }
          state = Start
          row_line = if crlf_tail { line } else { line + 1 }
        }
      }
      if !crlf_tail {
        line += 1
      }
      continue
    }
    match (state, ch) {
      (Start, '"') => state = Quoted(line)
      (Quoted(opening), '"') => state = AfterQuote(opening)
      (AfterQuote(opening), '"') => {
        field.write_char('"')
        state = Quoted(opening)
      }
      (Quoted(_), _) => field.write_char(ch)
      (_, ',') => {
        fields.push(field.to_string())
        field.reset()
        state = Start
      }
      (Plain, '"') => return Err("line \{line}: quote inside an unquoted field")
      (AfterQuote(_), _) =>
        return Err("line \{line}: unexpected character after closing quote")
      _ => {
        field.write_char(ch)
        state = Plain
      }
    }
  }
  if state is Quoted(opening) {
    return Err(
      "line \{opening}: unclosed quoted field at end of input (line \{line})",
    )
  }
  if !fields.is_empty() || !(state is Start) {
    fields.push(field.to_string())
    rows.push({ line: row_line, fields, })
  }
  Ok(rows)
}
