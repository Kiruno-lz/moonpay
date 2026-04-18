///|
/// Persistence module for MOONKEY wallet - JSON file storage
pub struct Persistence {
  data_dir : String
}

///|
pub fn Persistence::new(data_dir : String) -> Persistence {
  Persistence::{ data_dir, }
}

///|
pub fn Persistence::init(self : Persistence) -> Result[Unit, String] {
  @moonbitlang/x/fs.create_dir(self.data_dir) catch {
    IOError(_) => return Ok(())
  }
  let wallets_dir = self.data_dir + "/wallets"
  @moonbitlang/x/fs.create_dir(wallets_dir) catch {
    IOError(_) => return Ok(())
  }
  let sessions_dir = self.data_dir + "/sessions"
  @moonbitlang/x/fs.create_dir(sessions_dir) catch {
    IOError(_) => return Ok(())
  }
  let audit_dir = self.data_dir + "/audit"
  @moonbitlang/x/fs.create_dir(audit_dir) catch {
    IOError(_) => return Ok(())
  }
  Ok(())
}

///|
pub fn Persistence::load_wallet_store(self : Persistence) -> WalletStore {
  let store = WalletStore::new()
  let wallets_dir = self.data_dir + "/wallets"
  if !@moonbitlang/x/fs.path_exists(wallets_dir) {
    return store
  }
  let files = @moonbitlang/x/fs.read_dir(wallets_dir) catch { IOError(_) => [] }
  for file in files {
    if ends_with(file, ".json") {
      let path = wallets_dir + "/" + file
      let content = @moonbitlang/x/fs.read_file_to_string(path) catch {
        IOError(_) => ""
      }
      if content != "" {
        let wallet = parse_wallet(content)
        ignore(store.add_wallet(wallet))
      }
    }
  }
  store
}

///|
fn parse_wallet(content : String) -> Wallet {
  let name = extract_str(content, "name")
  let address = extract_str(content, "address")
  let chain = extract_str_or_default(content, "chain", "ethereum")
  let created_at = extract_num(content, "created_at")
  Wallet::{ name, address, chain, created_at }
}

///|
pub fn Persistence::save_wallet(
  self : Persistence,
  wallet : Wallet,
) -> Result[Unit, String] {
  let wallets_dir = self.data_dir + "/wallets"
  let filename = sanename(wallet.name)
  let path = wallets_dir + "/" + filename + ".json"
  let json_str = make_wallet_json(wallet)
  try {
    @moonbitlang/x/fs.write_string_to_file(path, json_str)
    Ok(())
  } catch {
    IOError(msg) => Err(msg)
  }
}

///|
pub fn Persistence::remove_wallet(
  self : Persistence,
  name : String,
) -> Result[Unit, String] {
  let wallets_dir = self.data_dir + "/wallets"
  let filename = sanename(name)
  let path = wallets_dir + "/" + filename + ".json"
  try {
    @moonbitlang/x/fs.remove_file(path)
    Ok(())
  } catch {
    IOError(msg) => Err(msg)
  }
}

///|
fn make_wallet_json(wallet : Wallet) -> String {
  let esc_name = json_escape(wallet.name)
  let esc_addr = json_escape(wallet.address)
  let esc_chain = json_escape(wallet.chain)
  let mut s = ""
  s = s + "{\"name\":\"" + esc_name + "\","
  s = s + "\"address\":\"" + esc_addr + "\","
  s = s + "\"chain\":\"" + esc_chain + "\","
  s = s + "\"created_at\":" + uint64_to_string(wallet.created_at) + "}"
  s
}

///|
pub fn Persistence::load_session_store(self : Persistence) -> SessionStore {
  let store = SessionStore::new()
  let sessions_dir = self.data_dir + "/sessions"
  if !@moonbitlang/x/fs.path_exists(sessions_dir) {
    return store
  }
  let files = @moonbitlang/x/fs.read_dir(sessions_dir) catch {
    IOError(_) => []
  }
  for file in files {
    if ends_with(file, ".json") {
      let path = sessions_dir + "/" + file
      let content = @moonbitlang/x/fs.read_file_to_string(path) catch {
        IOError(_) => ""
      }
      if content != "" {
        let session = parse_session(content)
        ignore(store.sessions.set(session.id, session))
      }
    }
  }
  store
}

///|
fn parse_session(content : String) -> Session {
  let id = extract_str(content, "id")
  let wallet_name = extract_str(content, "wallet_name")
  let permissions = extract_permissions(content)
  let created_at = extract_num(content, "created_at")
  let expires_at = extract_optnum(content, "expires_at")
  Session::{ id, wallet_name, permissions, created_at, expires_at }
}

///|
fn extract_permissions(content : String) -> Array[Permission] {
  let perms : Array[Permission] = []
  // Find the opening [ after "permissions":[
  match find_literal(content, "\"permissions\":[") {
    Some(pos) => {
      let rest = substring(content, pos + 14, content.length())
      let items = split_by_comma_outside_strings(rest)
      for item in items {
        let mut clean = trim(item)
        // Remove leading [ if present
        if clean.length() > 0 && clean[0].to_int() == 91 {
          clean = substring(clean, 1, clean.length())
        }
        // Remove trailing ] or } if present
        if clean.length() > 0 {
          let last_code = clean[clean.length() - 1].to_int()
          if last_code == 93 || last_code == 125 {
            clean = substring(clean, 0, clean.length() - 1)
          }
        }
        clean = trim(clean)
        // Skip empty or non-string items
        if clean.length() > 2 && clean[0].to_int() == 34 {
          // Find the matching closing quote
          let mut end_pos = -1
          for i in 1..<clean.length() {
            if clean[i].to_int() == 34 && clean[i - 1].to_int() != 92 {
              end_pos = i
              break
            }
          }
          if end_pos > 0 {
            let inner = trim(substring(clean, 1, end_pos))
            match Permission::parse(inner) {
              Ok(p) => perms.push(p)
              Err(_) => ()
            }
          }
        }
      }
      perms
    }
    None => perms
  }
}

///|
pub fn Persistence::save_session(
  self : Persistence,
  session : Session,
) -> Result[Unit, String] {
  let sessions_dir = self.data_dir + "/sessions"
  let path = sessions_dir + "/" + session.id + ".json"
  let json_str = make_session_json(session)
  try {
    @moonbitlang/x/fs.write_string_to_file(path, json_str)
    Ok(())
  } catch {
    IOError(msg) => Err(msg)
  }
}

///|
pub fn Persistence::remove_session(
  self : Persistence,
  session_id : String,
) -> Result[Unit, String] {
  let sessions_dir = self.data_dir + "/sessions"
  let path = sessions_dir + "/" + session_id + ".json"
  try {
    @moonbitlang/x/fs.remove_file(path)
    Ok(())
  } catch {
    IOError(msg) => Err(msg)
  }
}

///|
pub fn Persistence::remove_expired_sessions(
  self : Persistence,
  expired_ids : Array[String],
) -> Array[String] {
  let removed : Array[String] = []
  for id in expired_ids {
    let sessions_dir = self.data_dir + "/sessions"
    let path = sessions_dir + "/" + id + ".json"
    try {
      @moonbitlang/x/fs.remove_file(path)
      removed.push(id)
    } catch {
      IOError(_) => ()
    }
  }
  removed
}

///|
fn make_session_json(session : Session) -> String {
  let esc_id = json_escape(session.id)
  let esc_wname = json_escape(session.wallet_name)
  let mut s = ""
  s = s + "{\"id\":\"" + esc_id + "\","
  s = s + "\"wallet_name\":\"" + esc_wname + "\","
  s = s + "\"permissions\":["
  let mut first = true
  for p in session.permissions {
    if !first {
      s = s + ","
    }
    first = false
    s = s + "\"" + json_escape(p.to_string()) + "\""
  }
  s = s + "],"
  s = s + "\"created_at\":" + uint64_to_string(session.created_at) + ","
  match session.expires_at {
    Some(t) => s = s + "\"expires_at\":" + uint64_to_string(t)
    None => s = s + "\"expires_at\":null"
  }
  s = s + "}"
  s
}

///|
pub fn Persistence::load_audit_log(self : Persistence) -> AuditLog {
  let log = AuditLog::new()
  let audit_file = self.data_dir + "/audit/audit.json"
  if !@moonbitlang/x/fs.path_exists(audit_file) {
    return log
  }
  let content = @moonbitlang/x/fs.read_file_to_string(audit_file) catch {
    IOError(_) => "[]"
  }
  let entries = parse_audit_entries(content)
  for entry in entries {
    log.append(entry)
  }
  log
}

///|
fn parse_audit_entries(content : String) -> Array[AuditEntry] {
  let entries : Array[AuditEntry] = []
  match find_char(content, 91) {
    Some(a) => {
      let rest = substring(content, a + 1, content.length())
      let items = split_by_comma_outside_strings(rest)
      for item in items {
        let trimmed = trim(item)
        if trimmed.length() > 2 {
          let entry = parse_single_audit_entry(trimmed)
          entries.push(entry)
        }
      }
      entries
    }
    None => entries
  }
}

///|
fn parse_single_audit_entry(item : String) -> AuditEntry {
  let timestamp = extract_num(item, "timestamp")
  let action = extract_str(item, "action")
  let wallet = extract_optstr(item, "wallet")
  let details = extract_details(item)
  AuditEntry::{ timestamp, action, wallet, details }
}

///|
fn extract_details(content : String) -> Map[String, String] {
  let map : Map[String, String] = {}
  match find_literal(content, "\"details\"") {
    Some(pos) => {
      let rest = substring(content, pos + 10, content.length())
      match find_char(rest, 123) {
        Some(o) => {
          let rest2 = substring(rest, o + 1, rest.length())
          let pairs = split_by_comma_outside_strings(rest2)
          for pair in pairs {
            match split_by_colon(pair) {
              Some((k, v)) => {
                let key = unquote(trim(k))
                let value = unquote(trim(v))
                ignore(map.set(key, value))
              }
              None => ()
            }
          }
          map
        }
        None => map
      }
    }
    None => map
  }
}

///|
fn split_by_colon(s : String) -> (String, String)? {
  let len = s.length()
  let mut in_str = false
  let mut depth = 0
  for i in 0..<len {
    let c = s[i]
    let code = c.to_int()
    if code == 34 {
      in_str = !in_str
    } else if !in_str {
      if code == 123 || code == 91 {
        depth = depth + 1
      } else if code == 125 || code == 93 {
        depth = depth - 1
      } else if code == 58 && depth == 0 {
        let key = substring(s, 0, i)
        let val = substring(s, i + 1, len)
        return Some((key, val))
      }
    }
  }
  None
}

///|
pub fn Persistence::save_audit_log(
  self : Persistence,
  log : AuditLog,
) -> Result[Unit, String] {
  let audit_file = self.data_dir + "/audit/audit.json"
  let json_str = make_audit_json(log)
  try {
    @moonbitlang/x/fs.write_string_to_file(audit_file, json_str)
    Ok(())
  } catch {
    IOError(msg) => Err(msg)
  }
}

///|
fn make_audit_json(log : AuditLog) -> String {
  let mut s = "["
  let mut first = true
  for entry in log.entries {
    if !first {
      s = s + ","
    }
    first = false
    s = s + "{\"timestamp\":" + uint64_to_string(entry.timestamp) + ","
    s = s + "\"action\":\"" + json_escape(entry.action) + "\","
    match entry.wallet {
      Some(w) => s = s + "\"wallet\":\"" + json_escape(w) + "\","
      None => s = s + "\"wallet\":null,"
    }
    s = s + "\"details\":{"
    let mut dfirst = true
    for kv in entry.details {
      if !dfirst {
        s = s + ","
      }
      dfirst = false
      s = s + "\"" + json_escape(kv.0) + "\":\"" + json_escape(kv.1) + "\""
    }
    s = s + "}}"
  }
  s = s + "]"
  s
}

///|
fn uint64_to_string(n : UInt64) -> String {
  if n == 0UL {
    return "0"
  }
  let mut result = ""
  let mut num = n
  while num > 0UL {
    let digit = (num % 10UL).to_int()
    let ch = Int::unsafe_to_char(48 + digit)
    result = ch.to_string() + result
    num = num / 10UL
  }
  result
}

///|
fn json_escape(s : String) -> String {
  let mut result = ""
  for c in s {
    let code = c.to_int()
    if code == 34 {
      result = result + "\\\""
    } else if code == 92 {
      result = result + "\\\\"
    } else if code == 10 {
      result = result + "\\n"
    } else if code == 13 {
      result = result + "\\r"
    } else if code == 9 {
      result = result + "\\t"
    } else {
      result = result + c.to_string()
    }
  }
  result
}

///|
fn unquote(s : String) -> String {
  let len = s.length()
  if len >= 2 {
    let first_code = s[0].to_int()
    let last_code = s[len - 1].to_int()
    if first_code == 34 && last_code == 34 {
      return unescape_json(substring(s, 1, len - 1))
    }
  }
  unescape_json(s)
}

///|
fn unescape_json(s : String) -> String {
  let mut result = ""
  let len = s.length()
  let mut i = 0
  while i < len {
    let c_code = s[i].to_int()
    if c_code == 92 && i + 1 < len {
      let next_code = s[i + 1].to_int()
      if next_code == 34 {
        result = result + "\""
        i = i + 2
      } else if next_code == 92 {
        result = result + "\\"
        i = i + 2
      } else if next_code == 110 {
        result = result + "\n"
        i = i + 2
      } else if next_code == 114 {
        result = result + "\r"
        i = i + 2
      } else if next_code == 116 {
        result = result + "\t"
        i = i + 2
      } else {
        result = result + Int::unsafe_to_char(c_code).to_string()
        i = i + 1
      }
    } else {
      result = result + Int::unsafe_to_char(c_code).to_string()
      i = i + 1
    }
  }
  result
}

///|
fn sanename(name : String) -> String {
  let mut result = ""
  for c in name {
    let code = c.to_int()
    if (code >= 97 && code <= 122) ||
      (code >= 65 && code <= 90) ||
      (code >= 48 && code <= 57) ||
      code == 45 ||
      code == 95 {
      result = result + c.to_string()
    } else {
      result = result + "_"
    }
  }
  if result.length() == 0 {
    result = "unnamed"
  }
  result
}

///|
fn ends_with(s : String, suffix : String) -> Bool {
  let s_len = s.length()
  let suffix_len = suffix.length()
  if suffix_len > s_len {
    return false
  }
  for i in 0..<suffix_len {
    if s[s_len - suffix_len + i].to_int() != suffix[i].to_int() {
      return false
    }
  }
  true
}

///|
fn find_literal(s : String, lit : String) -> Int? {
  let s_len = s.length()
  let lit_len = lit.length()
  if lit_len > s_len {
    return None
  }
  for i in 0..<(s_len - lit_len + 1) {
    let mut found = true
    for j in 0..<lit_len {
      if s[i + j].to_int() != lit[j].to_int() {
        found = false
        break
      }
    }
    if found {
      return Some(i)
    }
  }
  None
}

///|
fn find_char(s : String, code : Int) -> Int? {
  let len = s.length()
  for i in 0..<len {
    if s[i].to_int() == code {
      return Some(i)
    }
  }
  None
}

///|
pub fn substring(s : String, start : Int, end : Int) -> String {
  let len = s.length()
  let actual_start = if start < 0 { 0 } else { start }
  let actual_end = if end > len { len } else { end }
  if actual_start >= actual_end {
    return ""
  }
  // In WASM, s[i] returns UInt16 (code point), not Char
  // Need to convert each code point to Char and build a new string
  let mut result = ""
  for i in actual_start..<actual_end {
    let code = s[i].to_int()
    result = result + Int::unsafe_to_char(code).to_string()
  }
  result
}

///|
fn trim(s : String) -> String {
  let len = s.length()
  let mut start = 0
  let mut end = len
  while start < len {
    let code = s[start].to_int()
    if code == 32 || code == 9 || code == 10 || code == 13 {
      start = start + 1
    } else {
      break
    }
  }
  while end > start {
    let code = s[end - 1].to_int()
    if code == 32 || code == 9 || code == 10 || code == 13 {
      end = end - 1
    } else {
      break
    }
  }
  substring(s, start, end)
}

///|
fn split_by_comma_outside_strings(s : String) -> Array[String] {
  let items : Array[String] = []
  let mut current = ""
  let mut in_str = false
  let mut depth = 0
  let len = s.length()
  for i in 0..<len {
    let code = s[i].to_int()
    if code == 34 {
      in_str = !in_str
      current = current + Int::unsafe_to_char(code).to_string()
    } else if code == 91 {
      // Opening bracket
      depth = depth + 1
      if !in_str {
        current = current + Int::unsafe_to_char(code).to_string()
      }
    } else if code == 93 {
      // Closing bracket
      depth = depth - 1
      if !in_str {
        current = current + Int::unsafe_to_char(code).to_string()
      }
    } else if code == 44 {
      // Comma - split if at top level of current array/object (depth <= 1) and outside strings
      if depth <= 1 && !in_str && current.length() > 0 {
        items.push(current)
        current = ""
      }
    } else {
      current = current + Int::unsafe_to_char(code).to_string()
    }
  }
  if current.length() > 0 {
    items.push(current)
  }
  items
}

///|
fn extract_str(content : String, key : String) -> String {
  let pattern = key + "\":\""
  match find_literal(content, pattern) {
    Some(p) => {
      let rest = substring(content, p + pattern.length(), content.length())
      match find_char(rest, 34) {
        Some(e) => unescape_json(substring(rest, 0, e))
        None => ""
      }
    }
    None => ""
  }
}

///|
fn extract_str_or_default(
  content : String,
  key : String,
  default : String,
) -> String {
  let pattern = key + "\":\""
  match find_literal(content, pattern) {
    Some(p) => {
      let rest = substring(content, p + pattern.length(), content.length())
      match find_char(rest, 34) {
        Some(e) => unescape_json(substring(rest, 0, e))
        None => default
      }
    }
    None => default
  }
}

///|
fn extract_optstr(content : String, key : String) -> String? {
  let pattern = key + "\":\""
  match find_literal(content, pattern) {
    Some(p) => {
      let rest = substring(content, p + pattern.length(), content.length())
      let first_code = if rest.length() > 0 { rest[0].to_int() } else { 0 }
      if first_code == 110 { // 'n' for null
        return None
      }
      match find_char(rest, 34) {
        Some(e) => {
          let inner = substring(rest, 0, e)
          Some(unescape_json(inner))
        }
        None => None
      }
    }
    None => None
  }
}

///|
fn extract_num(content : String, key : String) -> UInt64 {
  let pattern = key + "\":"
  match find_literal(content, pattern) {
    Some(p) => {
      let rest = substring(content, p + pattern.length(), content.length())
      let mut num_str = ""
      for c in rest {
        let code = c.to_int()
        if code >= 48 && code <= 57 {
          num_str = num_str + c.to_string()
        } else if num_str.length() > 0 {
          break
        }
      }
      if num_str.length() > 0 {
        let n = string_to_int(num_str)
        n.reinterpret_as_uint64()
      } else {
        0UL
      }
    }
    None => 0UL
  }
}

///|
fn extract_optnum(content : String, key : String) -> UInt64? {
  let pattern = key + "\":"
  match find_literal(content, pattern) {
    Some(p) => {
      let rest = substring(content, p + pattern.length(), content.length())
      let first_code = if rest.length() > 0 { rest[0].to_int() } else { 0 }
      if first_code == 110 {
        return None
      }
      let mut num_str = ""
      for c in rest {
        let code = c.to_int()
        if code >= 48 && code <= 57 {
          num_str = num_str + c.to_string()
        } else if num_str.length() > 0 {
          break
        }
      }
      if num_str.length() > 0 {
        let n = string_to_int(num_str)
        Some(n.reinterpret_as_uint64())
      } else {
        None
      }
    }
    None => None
  }
}

///|
fn string_to_int(s : String) -> Int64 {
  let mut result : Int64 = 0L
  for c in s {
    let code = c.to_int()
    if code >= 48 && code <= 57 {
      result = result * 10L + (code - 48).to_int64()
    }
  }
  result
}

///|
test "extract_str works" {
  let content = "{\"name\":\"test123\",\"address\":\"0xabc\",\"chain\":\"solana\",\"created_at\":12345}"
  let name = extract_str(content, "name")
  assert_eq(name, "test123")
  let address = extract_str(content, "address")
  assert_eq(address, "0xabc")
  let chain = extract_str(content, "chain")
  assert_eq(chain, "solana")
}

///|
test "extract_permissions works" {
  let content = "{\"id\":\"test\",\"wallet_name\":\"prod\",\"permissions\":[\"view_balance\",\"spend:max=0.5\"],\"created_at\":12345}"
  let perms = extract_permissions(content)
  assert_eq(perms.length(), 2)
}

///|
test "split works" {
  let result = split_by_comma_outside_strings("\"a\",\"b\",\"c\"")
  assert_eq(result.length(), 3)
  assert_eq(trim(result[0]), "\"a\"")
  assert_eq(trim(result[1]), "\"b\"")
  assert_eq(trim(result[2]), "\"c\"")
}

///|
test "trim works" {
  assert_eq(trim("  hello  "), "hello")
  assert_eq(trim("\thello\t"), "hello")
  assert_eq(trim("hello"), "hello")
  assert_eq(trim("   "), "")
}

///|
test "substring works" {
  assert_eq(substring("hello world", 0, 5), "hello")
  assert_eq(substring("hello world", 6, 11), "world")
  assert_eq(substring("hello", 0, 0), "")
  assert_eq(substring("hello", 5, 10), "")
  assert_eq(substring("", 0, 5), "")
}

///|
test "json_escape works" {
  assert_eq(json_escape("hello"), "hello")
  assert_eq(json_escape("a\"b"), "a\\\"b")
  assert_eq(json_escape("a\\b"), "a\\\\b")
  assert_eq(json_escape("a\nb"), "a\\nb")
  assert_eq(json_escape("a\tb"), "a\\tb")
}

///|
test "unescape_json works" {
  assert_eq(unescape_json("hello"), "hello")
  assert_eq(unescape_json("a\\\"b"), "a\"b")
  assert_eq(unescape_json("a\\\\b"), "a\\b")
  assert_eq(unescape_json("a\\nb"), "a\nb")
  assert_eq(unescape_json("a\\tb"), "a\tb")
}

///|
test "extract_optstr works" {
  let content = "{\"name\":\"test\",\"optional\":null,\"other\":\"value\"}"
  assert_eq(extract_optstr(content, "name"), Some("test"))
  assert_eq(extract_optstr(content, "optional"), None)
  assert_eq(extract_optstr(content, "other"), Some("value"))
}

///|
test "extract_num works" {
  let content = "{\"a\":123,\"b\":456789}"
  assert_eq(extract_num(content, "a"), 123UL)
  assert_eq(extract_num(content, "b"), 456789UL)
  assert_eq(extract_num(content, "c"), 0UL)
}

///|
test "extract_optnum works" {
  let content = "{\"expires_at\":1776430114595}"
  assert_eq(extract_optnum(content, "expires_at"), Some(1776430114595UL))
  let content_null = "{\"expires_at\":null}"
  assert_eq(extract_optnum(content_null, "expires_at"), None)
  let content_missing = "{\"other\":123}"
  assert_eq(extract_optnum(content_missing, "expires_at"), None)
}

///|
test "string_to_int works" {
  assert_eq(string_to_int("123"), 123)
  assert_eq(string_to_int("0"), 0)
  assert_eq(string_to_int("456789"), 456789)
}

///|
test "sanename works" {
  assert_eq(sanename("test-wallet"), "test-wallet")
  assert_eq(sanename("test wallet"), "test_wallet")
  assert_eq(sanename("test@wallet!"), "test_wallet_")
  assert_eq(sanename(""), "unnamed")
}

///|
test "uint64_to_string works" {
  assert_eq(uint64_to_string(0UL), "0")
  assert_eq(uint64_to_string(123UL), "123")
  assert_eq(uint64_to_string(1000000UL), "1000000")
}

///|
test "ends_with works" {
  assert_true(ends_with("hello.txt", ".txt"))
  assert_false(ends_with("hello.txt", ".csv"))
  assert_true(ends_with("test", "st"))
  assert_true(ends_with("test", "est"))
  assert_true(ends_with("", ""))
  assert_false(ends_with("test", "test123"))
}

///|
test "find_char works" {
  assert_eq(find_char("hello", 108), Some(2))
  assert_eq(find_char("hello", 120), None)
  assert_eq(find_char("", 97), None)
  assert_eq(find_char("abc", 97), Some(0))
  assert_eq(find_char("abc", 99), Some(2))
}

///|
test "extract_str edge cases" {
  let content = "{\"name\":\"test\",\"missing\":null}"
  assert_eq(extract_str(content, "name"), "test")
  assert_eq(extract_str(content, "missing"), "")
  assert_eq(extract_str(content, "nonexistent"), "")
}

///|
test "extract_str_or_default edge cases" {
  let content = "{\"name\":\"test\",\"empty\":null}"
  assert_eq(extract_str_or_default(content, "name", "default"), "test")
  assert_eq(extract_str_or_default(content, "missing", "default"), "default")
}

///|
test "split_by_comma_complex cases" {
  let result = split_by_comma_outside_strings("\"a\",\"b\",\"c\"")
  assert_eq(result.length(), 3)

  let simple = "a,b,c"
  let simple_result = split_by_comma_outside_strings(simple)
  assert_eq(simple_result.length(), 3)
}

///|
test "substring edge cases" {
  assert_eq(substring("hello", -5, 10), "hello")
  assert_eq(substring("hello", 0, 100), "hello")
  assert_eq(substring("", 0, 10), "")
}

///|
test "sanename special characters" {
  assert_eq(sanename("hello-world"), "hello-world")
  assert_eq(sanename("hello world"), "hello_world")
  assert_eq(sanename("hello@world!"), "hello_world_")
  assert_eq(sanename("Test123"), "Test123")
  assert_eq(sanename("UPPER_CASE"), "UPPER_CASE")
  assert_eq(sanename(""), "unnamed")
}

///|
test "find_literal works" {
  assert_eq(find_literal("hello world", "world"), Some(6))
  assert_eq(find_literal("hello world", "hello"), Some(0))
  assert_eq(find_literal("hello world", "xyz"), None)
  assert_eq(find_literal("hello", "hello"), Some(0))
  assert_eq(find_literal("abc", "abcd"), None)
}

///|
test "find_literal edge cases" {
  assert_eq(find_literal("", ""), Some(0))
  assert_eq(find_literal("", "a"), None)
  assert_eq(find_literal("abc", ""), Some(0))
}

///|
test "unquote works" {
  assert_eq(unquote("\"hello\""), "hello")
  assert_eq(unquote("hello"), "hello")
  assert_eq(unquote("\"\\\"quoted\\\"\""), "\"quoted\"")
  assert_eq(unquote("\"\""), "")
  assert_eq(unquote("\"\"x"), "\"\"x")
}

///|
test "split_by_colon works" {
  assert_eq(split_by_colon("\"key\":\"value\""), Some(("\"key\"", "\"value\"")))
  assert_eq(split_by_colon("key:value"), Some(("key", "value")))
  assert_eq(split_by_colon("no colon here"), None)
  assert_eq(
    split_by_colon("nested:\"a:b\":value"),
    Some(("nested", "\"a:b\":value")),
  )
}

///|
test "split_by_colon edge cases" {
  assert_eq(split_by_colon(":"), Some(("", "")))
  assert_eq(split_by_colon("key:"), Some(("key", "")))
  assert_eq(split_by_colon(":value"), Some(("", "value")))
}

///|
test "uint64_to_string large numbers" {
  assert_eq(uint64_to_string(9999999999UL), "9999999999")
  assert_eq(uint64_to_string(10000000000UL), "10000000000")
  assert_eq(uint64_to_string(1UL), "1")
}

///|
test "string_to_int edge cases" {
  assert_eq(string_to_int(""), 0L)
  assert_eq(string_to_int("0"), 0L)
  assert_eq(string_to_int("0001"), 1L)
  assert_eq(string_to_int("12345"), 12345L)
}
