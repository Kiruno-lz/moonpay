///|
/// Storage module for MOONKEY wallet
pub struct Config {
  version : String
  data_dir : String
  default_wallet : String?
}

///|
pub fn Config::default() -> Config {
  Config::{ version: "0.1.0", data_dir: "~/.moonkey", default_wallet: None }
}

///|
pub(all) struct Wallet {
  name : String
  address : String
  chain : String
  created_at : UInt64
}

///|
pub struct WalletStore {
  wallets : Map[String, Wallet]
}

///|
pub fn WalletStore::new() -> WalletStore {
  WalletStore::{ wallets: {} }
}

///|
pub fn WalletStore::add_wallet(
  self : WalletStore,
  wallet : Wallet,
) -> Result[Unit, String] {
  if self.wallets.contains(wallet.name) {
    Err("Wallet already exists")
  } else {
    ignore(self.wallets.set(wallet.name, wallet))
    Ok(())
  }
}

///|
pub fn WalletStore::get_wallet(self : WalletStore, name : String) -> Wallet? {
  self.wallets.get(name)
}

///|
pub fn WalletStore::list_wallets(self : WalletStore) -> Array[Wallet] {
  self.wallets.values().collect()
}

///|
pub fn WalletStore::remove_wallet(
  self : WalletStore,
  name : String,
) -> Result[Unit, String] {
  if !self.wallets.contains(name) {
    Err("Wallet not found")
  } else {
    ignore(self.wallets.remove(name))
    Ok(())
  }
}

///|
pub struct Session {
  id : String
  wallet_name : String
  permissions : Array[Permission]
  created_at : UInt64
  expires_at : UInt64?
}

///|
pub fn Session::is_expired(self : Session, now : UInt64) -> Bool {
  match self.expires_at {
    Some(exp) => now >= exp
    None => false
  }
}

///|
pub fn Session::time_remaining(self : Session, now : UInt64) -> UInt64? {
  match self.expires_at {
    Some(exp) => if now >= exp { None } else { Some(exp - now) }
    None => None
  }
}

///|
pub enum Permission {
  SpendMax(Double)
  SpendDaily(Double)
  ViewBalance
  ViewTransactions
}

///|
pub fn Permission::parse(s : String) -> Result[Permission, String] {
  if s == "view_balance" {
    Ok(ViewBalance)
  } else if s == "view_transactions" {
    Ok(ViewTransactions)
  } else if s.has_prefix("spend:max=") {
    let rest = s[10:].to_string()
    match parse_amount(rest) {
      Ok(v) => Ok(SpendMax(v))
      Err(e) => Err(e)
    }
  } else if s.has_prefix("spend:daily=") {
    let rest = s[12:].to_string()
    match parse_amount(rest) {
      Ok(v) => Ok(SpendDaily(v))
      Err(e) => Err(e)
    }
  } else {
    Err("Unknown permission")
  }
}

///|
fn parse_amount(s : String) -> Result[Double, String] {
  let mut i = 0
  let len = s.length()
  let mut result = 0.0
  let mut dec = -1.0
  let mut neg = false

  if len > 0 {
    let first_code = s[0].to_int()
    if first_code == 45 { // '-'
      neg = true
      i = 1
    }
  }

  while i < len {
    let c_code = s[i].to_int()
    if c_code == 46 { // '.'
      if dec >= 0.0 {
        return Err("Invalid number")
      }
      dec = 1.0
    } else {
      let digit = c_code - 48 // '0' = 48
      if digit < 0 || digit > 9 {
        return Err("Invalid number")
      }
      if dec >= 0.0 {
        dec = dec * 0.1
        result = result + digit.to_double() * dec
      } else {
        result = result * 10.0 + digit.to_double()
      }
    }
    i = i + 1
  }

  if neg {
    result = -result
  }
  Ok(result)
}

///|
pub fn Permission::to_string(self : Permission) -> String {
  match self {
    ViewBalance => "view_balance"
    ViewTransactions => "view_transactions"
    SpendMax(amount) => "spend:max=\{amount}"
    SpendDaily(amount) => "spend:daily=\{amount}"
  }
}

///|
pub enum Action {
  ViewBalance
  ViewTransactions
  Spend(Double)
}

///|
pub struct PermissionValidator {
  permissions : Array[Permission]
}

///|
pub fn PermissionValidator::new(
  permissions : Array[Permission],
) -> PermissionValidator {
  PermissionValidator::{ permissions, }
}

///|
pub fn PermissionValidator::can_perform(
  self : PermissionValidator,
  action : Action,
) -> Bool {
  for perm in self.permissions {
    match (perm, action) {
      (ViewBalance, ViewBalance) => return true
      (ViewTransactions, ViewTransactions) => return true
      (SpendMax(max_amount), Spend(amount)) =>
        if amount <= max_amount {
          return true
        }
      _ => ()
    }
  }
  false
}

///|
pub fn PermissionValidator::can_view_balance(
  self : PermissionValidator,
) -> Bool {
  for perm in self.permissions {
    match perm {
      ViewBalance => return true
      _ => ()
    }
  }
  false
}

///|
pub fn PermissionValidator::can_view_transactions(
  self : PermissionValidator,
) -> Bool {
  for perm in self.permissions {
    match perm {
      ViewTransactions => return true
      _ => ()
    }
  }
  false
}

///|
pub fn PermissionValidator::can_spend(
  self : PermissionValidator,
  amount : Double,
) -> Bool {
  for perm in self.permissions {
    match perm {
      SpendMax(max_amount) => if amount <= max_amount { return true }
      _ => ()
    }
  }
  false
}

///|
pub fn PermissionValidator::get_spend_limit(
  self : PermissionValidator,
) -> Double {
  let mut max_limit = 0.0
  for perm in self.permissions {
    match perm {
      SpendMax(amount) => if amount > max_limit { max_limit = amount }
      _ => ()
    }
  }
  max_limit
}

///|
pub struct SessionStore {
  sessions : Map[String, Session]
}

///|
pub fn SessionStore::new() -> SessionStore {
  SessionStore::{ sessions: {} }
}

///|
pub fn SessionStore::create_session(
  self : SessionStore,
  id : String,
  wallet_name : String,
  permissions : Array[Permission],
  created_at : UInt64,
  expires_at : UInt64?,
) -> Result[Session, String] {
  if self.sessions.contains(id) {
    Err("Session already exists")
  } else {
    let session = Session::{
      id,
      wallet_name,
      permissions,
      created_at,
      expires_at,
    }
    ignore(self.sessions.set(id, session))
    Ok(session)
  }
}

///|
pub fn SessionStore::get_session(self : SessionStore, id : String) -> Session? {
  self.sessions.get(id)
}

///|
pub fn SessionStore::remove_session(
  self : SessionStore,
  id : String,
) -> Result[Unit, String] {
  if !self.sessions.contains(id) {
    Err("Session not found")
  } else {
    ignore(self.sessions.remove(id))
    Ok(())
  }
}

///|
pub fn SessionStore::list_sessions(self : SessionStore) -> Array[Session] {
  self.sessions.values().collect()
}

///|
pub fn SessionStore::list_active_sessions(
  self : SessionStore,
  now : UInt64,
) -> Array[Session] {
  let result : Array[Session] = []
  for session in self.sessions.values() {
    if !session.is_expired(now) {
      result.push(session)
    }
  }
  result
}

///|
pub fn SessionStore::remove_expired_sessions(
  self : SessionStore,
  now : UInt64,
) -> Array[String] {
  let expired_ids : Array[String] = []
  let ids_to_remove : Array[String] = []
  for session in self.sessions.values() {
    if session.is_expired(now) {
      expired_ids.push(session.id)
      ids_to_remove.push(session.id)
    }
  }
  for id in ids_to_remove {
    ignore(self.sessions.remove(id))
  }
  expired_ids
}

///|
pub(all) struct AgentRequest {
  session_id : String
  op : String
  params : Map[String, String]
  timestamp : UInt64
  signature : String?
}

///|
pub fn AgentRequest::new(
  session_id : String,
  op : String,
  params : Map[String, String],
  timestamp : UInt64,
) -> AgentRequest {
  AgentRequest::{ session_id, op, params, timestamp, signature: None }
}

///|
pub enum AgentResponse {
  Success(Map[String, String])
  Error(Int, String)
  Forbidden(String)
  Unauthorized(String)
}

///|
pub fn AgentResponse::is_success(self : AgentResponse) -> Bool {
  match self {
    Success(_) => true
    _ => false
  }
}

///|
pub fn AgentResponse::to_string(self : AgentResponse) -> String {
  match self {
    Success(data) => {
      let mut s = "OK"
      for kv in data {
        let (k, v) = kv
        s = s + " \{k}=\{v}"
      }
      s
    }
    Error(code, msg) => "ERROR[\{code}]: \{msg}"
    Forbidden(reason) => "FORBIDDEN: \{reason}"
    Unauthorized(msg) => "UNAUTHORIZED: \{msg}"
  }
}

///|
pub struct AgentContext {
  session : Session
  validator : PermissionValidator
}

///|
pub fn AgentContext::new(session : Session) -> AgentContext {
  let validator = PermissionValidator::new(session.permissions)
  AgentContext::{ session, validator }
}

///|
pub fn AgentContext::authenticate(
  session_id : String,
  sessions : SessionStore,
  now : UInt64,
) -> Result[AgentContext, AgentResponse] {
  match sessions.get_session(session_id) {
    Some(session) =>
      if session.is_expired(now) {
        Err(Forbidden("Session expired"))
      } else {
        Ok(AgentContext::new(session))
      }
    None => Err(Unauthorized("Session not found"))
  }
}

///|
pub fn AgentContext::check_permission(
  self : AgentContext,
  action : Action,
) -> Result[Unit, AgentResponse] {
  if self.validator.can_perform(action) {
    Ok(())
  } else {
    let reason = match action {
      ViewBalance => "view_balance"
      ViewTransactions => "view_transactions"
      Spend(_) => "spend up to \{self.validator.get_spend_limit()} ETH"
    }
    Err(Forbidden("Permission denied: \{reason}"))
  }
}

///|
pub fn AgentContext::execute(
  self : AgentContext,
  request : AgentRequest,
  _now : UInt64,
) -> AgentResponse {
  let op = request.op
  match op {
    "balance" => self.handle_balance()
    "transactions" => self.handle_transactions()
    "send" => self.handle_send(request)
    _ => AgentResponse::Error(-32601, "Method not found: \{op}")
  }
}

///|
fn AgentContext::handle_balance(self : AgentContext) -> AgentResponse {
  match self.check_permission(ViewBalance) {
    Ok(_) => {
      let data : Map[String, String] = {
        "wallet": self.session.wallet_name,
        "balance": "0.0",
        "unit": "ETH",
      }
      Success(data)
    }
    Err(e) => e
  }
}

///|
fn AgentContext::handle_transactions(self : AgentContext) -> AgentResponse {
  match self.check_permission(ViewTransactions) {
    Ok(_) => {
      let data : Map[String, String] = {
        "wallet": self.session.wallet_name,
        "transactions": "[]",
      }
      Success(data)
    }
    Err(e) => e
  }
}

///|
fn AgentContext::handle_send(
  self : AgentContext,
  request : AgentRequest,
) -> AgentResponse {
  match request.params.get("amount") {
    Some(amount_str) =>
      match parse_amount_str(amount_str) {
        Ok(amount) =>
          match self.check_permission(Spend(amount)) {
            Ok(_) => {
              let to = request.params.get("to").unwrap_or("unknown")
              let data : Map[String, String] = {
                "tx": "simulated",
                "to": to,
                "amount": amount_str,
              }
              Success(data)
            }
            Err(e) => e
          }
        Err(msg) => AgentResponse::Error(-32602, "Invalid amount: \{msg}")
      }
    None => AgentResponse::Error(-32602, "Missing required parameter: amount")
  }
}

///|
fn parse_amount_str(s : String) -> Result[Double, String] {
  let mut result = 0.0
  let mut dec = -1.0
  let mut i = 0
  let len = s.length()

  while i < len {
    let c = s[i]
    if c == '.' {
      if dec >= 0.0 {
        return Err("Multiple decimal points")
      }
      dec = 1.0
    } else {
      let digit = c.to_int() - 48
      if digit >= 0 && digit <= 9 {
        if dec >= 0.0 {
          dec = dec * 0.1
          result = result + digit.to_double() * dec
        } else {
          result = result * 10.0 + digit.to_double()
        }
      } else {
        return Err("Invalid character")
      }
    }
    i = i + 1
  }
  Ok(result)
}

///|
test "AgentContext authenticate valid session" {
  let store = SessionStore::new()
  ignore(store.create_session("s1", "wallet1", [ViewBalance], 1000UL, None))
  let ctx = AgentContext::authenticate("s1", store, 2000UL)
  assert_true(ctx is Ok(_))
}

///|
test "AgentContext authenticate expired session" {
  let store = SessionStore::new()
  ignore(
    store.create_session("s1", "wallet1", [ViewBalance], 1000UL, Some(2000UL)),
  )
  let ctx = AgentContext::authenticate("s1", store, 3000UL)
  assert_true(ctx is Err(Forbidden(_)))
}

///|
test "AgentContext authenticate nonexistent session" {
  let store = SessionStore::new()
  let ctx = AgentContext::authenticate("nonexistent", store, 1000UL)
  assert_true(ctx is Err(Unauthorized(_)))
}

///|
test "AgentContext permission check" {
  let session = Session::{
    id: "s1",
    wallet_name: "wallet1",
    permissions: [ViewBalance, SpendMax(1.0)],
    created_at: 1000UL,
    expires_at: None,
  }
  let ctx = AgentContext::new(session)

  assert_true(ctx.check_permission(ViewBalance) is Ok(_))
  assert_true(ctx.check_permission(ViewTransactions) is Err(Forbidden(_)))
  assert_true(ctx.check_permission(Spend(0.5)) is Ok(_))
  assert_true(ctx.check_permission(Spend(2.0)) is Err(Forbidden(_)))
}

///|
test "AgentResponse to_string" {
  let data : Map[String, String] = { "key": "value" }
  let success = AgentResponse::Success(data)
  assert_true(success.to_string().has_prefix("OK"))

  let error = AgentResponse::Error(404, "Not found")
  assert_true(error.to_string().contains("404"))

  let forbidden = AgentResponse::Forbidden("no permission")
  assert_true(forbidden.to_string().contains("FORBIDDEN"))
}

///|
test "parse_amount_str" {
  assert_eq(parse_amount_str("1.5"), Ok(1.5))
  assert_eq(parse_amount_str("100"), Ok(100.0))
  assert_true(parse_amount_str("0.001") is Ok(_))
  assert_true(parse_amount_str("abc") is Err(_))
  assert_true(parse_amount_str("1.2.3") is Err(_))
}

///|
pub struct AuditEntry {
  timestamp : UInt64
  action : String
  wallet : String?
  details : Map[String, String]
}

///|
pub struct AuditLog {
  mut entries : Array[AuditEntry]
}

///|
pub fn AuditLog::new() -> AuditLog {
  AuditLog::{ entries: [] }
}

///|
pub fn AuditLog::append(self : AuditLog, entry : AuditEntry) -> Unit {
  self.entries.push(entry)
}

///|
pub fn AuditLog::log_action(
  self : AuditLog,
  timestamp : UInt64,
  action : String,
  wallet : String?,
  details : Map[String, String],
) -> Unit {
  let entry = AuditEntry::{ timestamp, action, wallet, details }
  self.append(entry)
}

///|
pub fn AuditLog::get_entries(self : AuditLog) -> Array[AuditEntry] {
  self.entries
}

///|
pub fn AuditLog::remove_invalid_entries(self : AuditLog) -> Int {
  let original_count = self.entries.length()
  let valid_entries : Array[AuditEntry] = []
  for entry in self.entries {
    if entry.timestamp > 0UL && entry.action != "" {
      valid_entries.push(entry)
    }
  }
  self.entries = valid_entries
  original_count - self.entries.length()
}

///|
pub fn AuditLog::compact(self : AuditLog) -> Int {
  let original_count = self.entries.length()
  let seen : Map[String, Bool] = {}
  let unique_entries : Array[AuditEntry] = []
  for entry in self.entries {
    let key = "\{entry.timestamp}-\{entry.action}-\{entry.wallet}"
    if !seen.contains(key) {
      seen.set(key, true)
      unique_entries.push(entry)
    }
  }
  self.entries = unique_entries
  original_count - self.entries.length()
}

///|
test "AuditLog remove_invalid_entries" {
  let log = AuditLog::new()
  log.log_action(0UL, "", None, {})
  log.log_action(1000UL, "test", Some("wallet1"), {})
  log.log_action(2000UL, "", None, {})
  let removed = log.remove_invalid_entries()
  assert_eq(removed, 2)
  assert_eq(log.entries.length(), 1)
  assert_eq(log.entries[0].timestamp, 1000UL)
}

///|
test "AuditLog compact removes duplicates" {
  let log = AuditLog::new()
  log.log_action(1000UL, "test", Some("wallet1"), {})
  log.log_action(1000UL, "test", Some("wallet1"), {})
  log.log_action(2000UL, "test", Some("wallet1"), {})
  let removed = log.compact()
  assert_eq(removed, 1)
  assert_eq(log.entries.length(), 2)
}

///|
test "AuditLog compact keeps different entries" {
  let log = AuditLog::new()
  log.log_action(1000UL, "test1", Some("wallet1"), {})
  log.log_action(1000UL, "test2", Some("wallet1"), {})
  log.log_action(1000UL, "test1", Some("wallet2"), {})
  let removed = log.compact()
  assert_eq(removed, 0)
  assert_eq(log.entries.length(), 3)
}

///|
test "PermissionValidator can_view_balance" {
  let perms : Array[Permission] = [ViewBalance]
  let validator = PermissionValidator::new(perms)
  assert_true(validator.can_view_balance())
  assert_false(validator.can_view_transactions())
}

///|
test "PermissionValidator can_spend" {
  let perms : Array[Permission] = [SpendMax(1.5)]
  let validator = PermissionValidator::new(perms)
  assert_true(validator.can_spend(1.0))
  assert_true(validator.can_spend(1.5))
  assert_false(validator.can_spend(2.0))
  assert_eq(validator.get_spend_limit(), 1.5)
}

///|
test "PermissionValidator multiple permissions" {
  let perms : Array[Permission] = [ViewBalance, ViewTransactions, SpendMax(0.5)]
  let validator = PermissionValidator::new(perms)
  assert_true(validator.can_view_balance())
  assert_true(validator.can_view_transactions())
  assert_true(validator.can_spend(0.3))
  assert_false(validator.can_spend(1.0))
  assert_eq(validator.get_spend_limit(), 0.5)
}

///|
test "PermissionValidator can_perform" {
  let perms : Array[Permission] = [ViewBalance, SpendMax(1.0)]
  let validator = PermissionValidator::new(perms)
  assert_true(validator.can_perform(ViewBalance))
  assert_true(validator.can_perform(Spend(0.5)))
  assert_false(validator.can_perform(ViewTransactions))
  assert_false(validator.can_perform(Spend(2.0)))
}

///|
test "Session is_expired" {
  let session_no_expiry = Session::{
    id: "test1",
    wallet_name: "wallet1",
    permissions: [],
    created_at: 1000UL,
    expires_at: None,
  }
  assert_false(session_no_expiry.is_expired(2000UL))
  assert_false(session_no_expiry.is_expired(999999999UL))

  let session_expired = Session::{
    id: "test2",
    wallet_name: "wallet1",
    permissions: [],
    created_at: 1000UL,
    expires_at: Some(2000UL),
  }
  assert_false(session_expired.is_expired(1999UL))
  assert_true(session_expired.is_expired(2000UL))
  assert_true(session_expired.is_expired(3000UL))
}

///|
test "Session time_remaining" {
  let session = Session::{
    id: "test",
    wallet_name: "wallet1",
    permissions: [],
    created_at: 1000UL,
    expires_at: Some(5000UL),
  }
  assert_eq(session.time_remaining(2000UL), Some(3000UL))
  assert_eq(session.time_remaining(5000UL), None)
  assert_eq(session.time_remaining(6000UL), None)

  let no_expiry = Session::{
    id: "test2",
    wallet_name: "wallet1",
    permissions: [],
    created_at: 1000UL,
    expires_at: None,
  }
  assert_eq(no_expiry.time_remaining(2000UL), None)
}

///|
test "SessionStore remove_expired_sessions" {
  let store = SessionStore::new()
  ignore(store.create_session("s1", "wallet1", [], 100UL, Some(200UL)))
  ignore(store.create_session("s2", "wallet1", [], 100UL, Some(500UL)))
  ignore(store.create_session("s3", "wallet1", [], 100UL, None))

  let expired = store.remove_expired_sessions(300UL)
  assert_eq(expired.length(), 1)
  assert_eq(expired[0], "s1")

  assert_eq(store.list_sessions().length(), 2)
  assert_true(store.get_session("s1") is None)
  assert_true(store.get_session("s2") is Some(_))
  assert_true(store.get_session("s3") is Some(_))
}

///|
test "SessionStore list_active_sessions" {
  let store = SessionStore::new()
  ignore(store.create_session("s1", "wallet1", [], 100UL, Some(200UL)))
  ignore(store.create_session("s2", "wallet1", [], 100UL, Some(500UL)))
  ignore(store.create_session("s3", "wallet1", [], 100UL, None))

  let active = store.list_active_sessions(300UL)
  assert_eq(active.length(), 2)
}

///|
test "WalletStore operations" {
  let store = WalletStore::new()
  let wallet = Wallet::{
    name: "test",
    address: "0x123",
    chain: "ethereum",
    created_at: 1000UL,
  }

  // Test add_wallet success
  assert_true(store.add_wallet(wallet) is Ok(_))

  // Test add_wallet duplicate
  assert_true(store.add_wallet(wallet) is Err(_))

  // Test get_wallet
  assert_true(store.get_wallet("test") is Some(_))
  assert_true(store.get_wallet("nonexistent") is None)

  // Test list_wallets
  assert_eq(store.list_wallets().length(), 1)

  // Test remove_wallet
  assert_true(store.remove_wallet("test") is Ok(_))
  assert_true(store.remove_wallet("nonexistent") is Err(_))
}

///|
test "SessionStore operations" {
  let store = SessionStore::new()
  let perms : Array[Permission] = [ViewBalance]

  // Test create_session success
  let session = store.create_session("s1", "wallet1", perms, 100UL, None)
  assert_true(session is Ok(_))

  // Test create_session duplicate
  assert_true(
    store.create_session("s1", "wallet1", perms, 100UL, None) is Err(_),
  )

  // Test get_session
  assert_true(store.get_session("s1") is Some(_))
  assert_true(store.get_session("nonexistent") is None)

  // Test list_sessions
  assert_eq(store.list_sessions().length(), 1)

  // Test remove_session
  assert_true(store.remove_session("s1") is Ok(_))
  assert_true(store.remove_session("nonexistent") is Err(_))
}

///|
test "Permission parse" {
  let r1 = Permission::parse("view_balance")
  assert_true(r1 is Ok(_))
  let r2 = Permission::parse("view_transactions")
  assert_true(r2 is Ok(_))
  let r3 = Permission::parse("spend:max=1.5")
  assert_true(r3 is Ok(_))
  let r4 = Permission::parse("spend:daily=10.0")
  assert_true(r4 is Ok(_))
  let r5 = Permission::parse("invalid")
  assert_true(r5 is Err(_))
}

///|
test "Permission to_string" {
  assert_eq(Permission::ViewBalance.to_string(), "view_balance")
  assert_eq(Permission::ViewTransactions.to_string(), "view_transactions")
  assert_eq(Permission::SpendMax(1.5).to_string(), "spend:max=1.5")
  // Note: Double to_string may not preserve trailing zeros
  assert_true(
    Permission::SpendDaily(10.0).to_string().has_prefix("spend:daily="),
  )
}

///|
test "AgentContext execute balance" {
  let session = Session::{
    id: "s1",
    wallet_name: "wallet1",
    permissions: [ViewBalance],
    created_at: 1000UL,
    expires_at: None,
  }
  let ctx = AgentContext::new(session)
  let request = AgentRequest::new("s1", "balance", {}, 1000UL)
  let response = ctx.execute(request, 2000UL)
  assert_true(response is Success(_))
}

///|
test "AgentContext execute transactions" {
  let session = Session::{
    id: "s1",
    wallet_name: "wallet1",
    permissions: [ViewTransactions],
    created_at: 1000UL,
    expires_at: None,
  }
  let ctx = AgentContext::new(session)
  let request = AgentRequest::new("s1", "transactions", {}, 1000UL)
  let response = ctx.execute(request, 2000UL)
  assert_true(response is Success(_))
}

///|
test "AgentContext execute send without permission" {
  let session = Session::{
    id: "s1",
    wallet_name: "wallet1",
    permissions: [ViewBalance],
    created_at: 1000UL,
    expires_at: None,
  }
  let ctx = AgentContext::new(session)
  let params : Map[String, String] = { "amount": "0.5" }
  let request = AgentRequest::new("s1", "send", params, 1000UL)
  let response = ctx.execute(request, 2000UL)
  assert_true(response is Forbidden(_))
}

///|
test "AgentContext execute send with permission" {
  let session = Session::{
    id: "s1",
    wallet_name: "wallet1",
    permissions: [SpendMax(1.0)],
    created_at: 1000UL,
    expires_at: None,
  }
  let ctx = AgentContext::new(session)
  let params : Map[String, String] = { "amount": "0.5", "to": "0x123" }
  let request = AgentRequest::new("s1", "send", params, 1000UL)
  let response = ctx.execute(request, 2000UL)
  assert_true(response is Success(_))
}

///|
test "AgentContext execute unknown method" {
  let session = Session::{
    id: "s1",
    wallet_name: "wallet1",
    permissions: [ViewBalance],
    created_at: 1000UL,
    expires_at: None,
  }
  let ctx = AgentContext::new(session)
  let request = AgentRequest::new("s1", "unknown_method", {}, 1000UL)
  let response = ctx.execute(request, 2000UL)
  match response {
    Error(code, _) => assert_eq(code, -32601)
    _ => assert_true(false)
  }
}

///|
test "AgentContext execute send with invalid amount" {
  let session = Session::{
    id: "s1",
    wallet_name: "wallet1",
    permissions: [SpendMax(1.0)],
    created_at: 1000UL,
    expires_at: None,
  }
  let ctx = AgentContext::new(session)
  let params : Map[String, String] = { "amount": "abc" }
  let request = AgentRequest::new("s1", "send", params, 1000UL)
  let response = ctx.execute(request, 2000UL)
  match response {
    Error(code, msg) => {
      assert_eq(code, -32602)
      assert_true(msg.contains("Invalid amount"))
    }
    _ => assert_true(false)
  }
}

///|
test "AgentContext execute send missing amount" {
  let session = Session::{
    id: "s1",
    wallet_name: "wallet1",
    permissions: [SpendMax(1.0)],
    created_at: 1000UL,
    expires_at: None,
  }
  let ctx = AgentContext::new(session)
  let params : Map[String, String] = {}
  let request = AgentRequest::new("s1", "send", params, 1000UL)
  let response = ctx.execute(request, 2000UL)
  match response {
    Error(code, msg) => {
      assert_eq(code, -32602)
      assert_true(msg.contains("Missing required parameter"))
    }
    _ => assert_true(false)
  }
}

///|
test "AgentResponse is_success" {
  let data : Map[String, String] = { "key": "value" }
  let success = AgentResponse::Success(data)
  assert_true(success.is_success())

  let error = AgentResponse::Error(500, "server error")
  assert_false(error.is_success())

  let forbidden = AgentResponse::Forbidden("access denied")
  assert_false(forbidden.is_success())

  let unauthorized = AgentResponse::Unauthorized("not logged in")
  assert_false(unauthorized.is_success())
}

///|
test "AuditLog get_entries" {
  let log = AuditLog::new()
  log.log_action(1000UL, "test", Some("wallet1"), {})
  let entries = log.get_entries()
  assert_eq(entries.length(), 1)
  assert_eq(entries[0].timestamp, 1000UL)
}

///|
test "AuditLog log_action" {
  let log = AuditLog::new()
  log.log_action(1000UL, "test.action", Some("wallet1"), { "key": "value" })
  let entries = log.get_entries()
  assert_eq(entries.length(), 1)
  match entries[0] {
    {
      timestamp: 1000UL,
      action: "test.action",
      wallet: Some("wallet1"),
      details,
    } =>
      match details.get("key") {
        Some(v) => assert_eq(v, "value")
        None => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "AuditEntry with no wallet" {
  let log = AuditLog::new()
  log.log_action(1000UL, "system.start", None, {})
  let entries = log.get_entries()
  assert_eq(entries.length(), 1)
}

///|
test "Config default values" {
  let config = Config::default()
  assert_eq(config.version, "0.1.0")
  assert_eq(config.data_dir, "~/.moonkey")
  assert_true(config.default_wallet is None)
}

///|
test "Permission parse errors" {
  assert_true(Permission::parse("invalid") is Err(_))
  assert_true(Permission::parse("spend:max=abc") is Err(_))
  assert_true(Permission::parse("") is Err(_))
  assert_true(Permission::parse("view_balance extra") is Err(_))
  assert_true(Permission::parse("spend:max=1.2.3") is Err(_))
  assert_true(Permission::parse("spend:unknown") is Err(_))
}

///|
test "Permission parse zero amount" {
  let result = Permission::parse("spend:max=0")
  match result {
    Ok(SpendMax(amount)) => assert_eq(amount, 0.0)
    _ => assert_true(false)
  }
}

///|
test "Permission parse negative amounts" {
  let result = Permission::parse("spend:max=-1.0")
  match result {
    Ok(SpendMax(amount)) => assert_true(amount < 0.0)
    _ => assert_true(false)
  }
}

///|
test "Permission to_string roundtrip" {
  let view_balance = Permission::parse("view_balance")
  match view_balance {
    Ok(p) => assert_eq(p.to_string(), "view_balance")
    _ => assert_true(false)
  }
  let spend = Permission::parse("spend:max=1.5")
  match spend {
    Ok(p) => assert_eq(p.to_string(), "spend:max=1.5")
    _ => assert_true(false)
  }
  let daily = Permission::parse("spend:daily=10.0")
  match daily {
    Ok(p) => assert_true(p.to_string().has_prefix("spend:daily="))
    _ => assert_true(false)
  }
}

///|
test "PermissionValidator empty permissions" {
  let validator = PermissionValidator::new([])
  assert_false(validator.can_view_balance())
  assert_false(validator.can_view_transactions())
  assert_false(validator.can_spend(0.1))
  assert_false(validator.can_perform(ViewBalance))
  assert_eq(validator.get_spend_limit(), 0.0)
}

///|
test "PermissionValidator spend boundary" {
  let validator = PermissionValidator::new([SpendMax(1.0)])
  assert_true(validator.can_spend(1.0))
  assert_true(validator.can_spend(0.999))
  assert_false(validator.can_spend(1.001))
}

///|
test "Session time_remaining boundary" {
  let session = Session::{
    id: "test",
    wallet_name: "wallet1",
    permissions: [],
    created_at: 1000UL,
    expires_at: Some(2000UL),
  }
  assert_eq(session.time_remaining(1999UL), Some(1UL))
  assert_eq(session.time_remaining(2000UL), None)
  assert_eq(session.time_remaining(2001UL), None)
}

///|
test "SessionStore list_active_sessions all expired" {
  let store = SessionStore::new()
  ignore(store.create_session("s1", "w1", [], 100UL, Some(100UL)))
  ignore(store.create_session("s2", "w1", [], 100UL, Some(200UL)))
  let active = store.list_active_sessions(500UL)
  assert_eq(active.length(), 0)
}

///|
test "AgentResponse error codes" {
  let error = AgentResponse::Error(-32600, "Invalid request")
  assert_true(error.to_string().contains("-32600"))
  let forbidden = AgentResponse::Forbidden("rate limited")
  assert_true(forbidden.to_string().contains("rate limited"))
  let unauthorized = AgentResponse::Unauthorized("expired")
  assert_true(unauthorized.to_string().contains("expired"))
}

// =============================================================================
// Transaction Types (Phase 2)
// =============================================================================

///|
pub(all) struct Transaction {
  to : String
  from : String
  value : String
  data : String
  gas_limit : UInt64
  gas_price : String
  nonce : UInt64
  chain_id : UInt64
}

///|
pub fn Transaction::new(
  to : String,
  from : String,
  value : String,
) -> Transaction {
  Transaction::{
    to,
    from,
    value,
    data: "",
    gas_limit: 21000UL,
    gas_price: "0",
    nonce: 0UL,
    chain_id: 1UL,
  }
}

///|
pub enum TxStatus {
  Unsigned
  Signed(String)
  Broadcasted(String)
  Failed(String)
}

///|
pub fn TxStatus::to_string(self : TxStatus) -> String {
  match self {
    Unsigned => "unsigned"
    Signed(sig) => "signed(\{sig[0:16]}...)"
    Broadcasted(hash) => "broadcasted(\{hash[0:16]}...)"
    Failed(reason) => "failed: \{reason}"
  }
}

///|
pub struct SignedTransaction {
  tx : Transaction
  signature : String
  raw_tx : String
}

///|
pub struct RpcConfig {
  url : String
  chain_id : UInt64
}

///|
pub fn RpcConfig::default() -> RpcConfig {
  RpcConfig::{ url: "https://eth-mainnet.g.alchemy.com/v2/demo", chain_id: 1UL }
}
