///|
/// Storage module for MOONKEY wallet

pub struct Config {
  version: String
  data_dir: String
  default_wallet: String?
}

pub fn Config::default() -> Config {
  Config::{
    version: "0.1.0",
    data_dir: "~/.moonkey",
    default_wallet: None,
  }
}

pub(all) struct Wallet {
  name: String
  address: String
  chain: String
  created_at: UInt64
}

pub struct WalletStore {
  wallets: Map[String, Wallet]
}

pub fn WalletStore::new() -> WalletStore {
  WalletStore::{ wallets: { } }
}

pub fn WalletStore::add_wallet(self: WalletStore, wallet: Wallet) -> Result[Unit, String] {
  if self.wallets.contains(wallet.name) {
    Err("Wallet already exists")
  } else {
    ignore(self.wallets.set(wallet.name, wallet))
    Ok(())
  }
}

pub fn WalletStore::get_wallet(self: WalletStore, name: String) -> Option[Wallet] {
  self.wallets.get(name)
}

pub fn WalletStore::list_wallets(self: WalletStore) -> Array[Wallet] {
  self.wallets.values().collect()
}

pub fn WalletStore::remove_wallet(self: WalletStore, name: String) -> Result[Unit, String] {
  if !self.wallets.contains(name) {
    Err("Wallet not found")
  } else {
    ignore(self.wallets.remove(name))
    Ok(())
  }
}

pub struct Session {
  id: String
  wallet_name: String
  permissions: Array[Permission]
  created_at: UInt64
  expires_at: UInt64?
}

pub enum Permission {
  SpendMax(Double)
  SpendDaily(Double)
  ViewBalance
  ViewTransactions
}

pub fn Permission::parse(s: String) -> Result[Permission, String] {
  if s == "view_balance" {
    Ok(ViewBalance)
  } else if s == "view_transactions" {
    Ok(ViewTransactions)
  } else if s.has_prefix("spend:max=") {
    let rest = s[9:].to_string()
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

fn parse_amount(s: String) -> Result[Double, String] {
  let mut i = 0
  let len = s.length()
  let mut result = 0.0
  let mut dec = -1.0
  let mut neg = false

  if len > 0 {
    let first = s[0]
    if first == '-' {
      neg = true
      i = 1
    }
  }

  while i < len {
    let c = s[i]
    if c == '.' {
      if dec >= 0.0 {
        return Err("Invalid number")
      }
      dec = 1.0
    } else {
      let mut digit = 0
      if c >= '0' && c <= '9' {
        digit = c.to_int() - '0'.to_int()
      } else {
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

  if neg { result = -result }
  Ok(result)
}

pub fn Permission::to_string(self: Permission) -> String {
  match self {
    ViewBalance => "view_balance"
    ViewTransactions => "view_transactions"
    SpendMax(amount) => "spend:max=\{amount}"
    SpendDaily(amount) => "spend:daily=\{amount}"
  }
}

pub struct SessionStore {
  sessions: Map[String, Session]
}

pub fn SessionStore::new() -> SessionStore {
  SessionStore::{ sessions: { } }
}

pub fn SessionStore::create_session(
  self: SessionStore,
  id: String,
  wallet_name: String,
  permissions: Array[Permission],
  created_at: UInt64,
  expires_at: UInt64?,
) -> Result[Session, String] {
  if self.sessions.contains(id) {
    Err("Session already exists")
  } else {
    let session = Session::{ id, wallet_name, permissions, created_at, expires_at }
    ignore(self.sessions.set(id, session))
    Ok(session)
  }
}

pub fn SessionStore::get_session(self: SessionStore, id: String) -> Option[Session] {
  self.sessions.get(id)
}

pub struct AuditEntry {
  timestamp: UInt64
  action: String
  wallet: String?
  details: Map[String, String]
}

pub struct AuditLog {
  entries: Array[AuditEntry]
}

pub fn AuditLog::new() -> AuditLog {
  AuditLog::{ entries: [] }
}

pub fn AuditLog::append(self: AuditLog, entry: AuditEntry) -> Unit {
  self.entries.push(entry)
}

pub fn AuditLog::log_action(
  self: AuditLog,
  timestamp: UInt64,
  action: String,
  wallet: String?,
  details: Map[String, String],
) -> Unit {
  let entry = AuditEntry::{ timestamp, action, wallet, details }
  self.append(entry)
}

pub fn AuditLog::get_entries(self: AuditLog) -> Array[AuditEntry] {
  self.entries
}
