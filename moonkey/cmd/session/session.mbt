///|
/// Session command handler
pub fn handle_session(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  if args.length() < 3 {
    println(
      "Usage: moonkey session create --wallet <name> --permissions <perms> [--expires <duration>]",
    )
    println("       moonkey session list [--all]")
    println("       moonkey session revoke --wallet <name> --session <id>")
    println("       moonkey session cleanup")
    return
  }

  let subcmd = args[2]
  match subcmd {
    "create" => handle_session_create(args, persist)
    "list" => handle_session_list(args, persist)
    "revoke" => handle_session_revoke(args, persist)
    "cleanup" => handle_session_cleanup(args, persist)
    "stats" => handle_session_stats(args, persist)
    _ => println("Unknown session command: \{subcmd}")
  }
}

///|
fn handle_session_create(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let wallet_name = get_session_flag(args, "--wallet", "")
  if wallet_name == "" {
    println("Error: --wallet is required")
    return
  }
  let perms_str = get_session_flag(args, "--permissions", "")
  if perms_str == "" {
    println("Error: --permissions is required")
    return
  }
  let wallet_store = persist.load_wallet_store()
  match wallet_store.get_wallet(wallet_name) {
    Some(_) => ignore(wallet_name)
    None => {
      println("Error: Wallet '\{wallet_name}' not found")
      return
    }
  }
  let perm_strings = perms_str.split(",")
  let permissions : Array[@username/moonkey/storage.Permission] = []
  let mut has_error = false
  for p in perm_strings {
    let p = p.to_string()
    match @username/moonkey/storage.Permission::parse(p) {
      Ok(perm) => permissions.push(perm)
      Err(e) => {
        println("Error parsing permission '\{p}': \{e}")
        has_error = true
      }
    }
  }
  if has_error {
    return
  }

  let expires_at = parse_expiration(get_session_flag(args, "--expires", ""))
  let id = @username/moonkey/cmd/crypto.generate_session_id()
  let now = @moonbitlang/core/env.now()
  let store = persist.load_session_store()
  match
    store.create_session(id, wallet_name, permissions, now, expires_at) {
    Ok(session) =>
      match persist.save_session(session) {
        Ok(_) => {
          let log = persist.load_audit_log()
          log.log_action(now, "session.created", Some(wallet_name), {
            "session_id": id,
          })
          ignore(persist.save_audit_log(log))
          println("Created session: \{id}")
          println("  Wallet: \{wallet_name}")
          match expires_at {
            Some(exp) => {
              let remaining = exp - now
              println("  Expires in: \{format_duration(remaining)}")
            }
            None => println("  Expires: never")
          }
          println("  Permissions:")
          for p in permissions {
            println("    - \{p.to_string()}")
          }
        }
        Err(e) => println("Error saving session: \{e}")
      }
    Err(e) => println("Error: \{e}")
  }
}

///|
fn handle_session_list(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let show_all = has_flag(args, "--all")
  let now = @moonbitlang/core/env.now()
  let store = persist.load_session_store()
  let sessions = if show_all {
    store.list_sessions()
  } else {
    store.list_active_sessions(now)
  }
  if sessions.is_empty() {
    if show_all {
      println("No sessions found.")
    } else {
      println("No active sessions found.")
      println(
        "  (Use 'moonkey session list --all' to see expired sessions)",
      )
    }
  } else {
    println("Sessions:")
    for session in sessions {
      let status = if session.is_expired(now) { " [EXPIRED]" } else { "" }
      println("  - \{session.id}\{status}")
      println("    Wallet: \{session.wallet_name}")
      match session.expires_at {
        Some(_) =>
          match session.time_remaining(now) {
            Some(r) => println("    Expires in: \{format_duration(r)}")
            None => println("    Expired")
          }
        None => println("    Expires: never")
      }
      println("    Permissions:")
      for p in session.permissions {
        println("      - \{p.to_string()}")
      }
    }
  }
}

///|
fn handle_session_revoke(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let wallet_name = get_session_flag(args, "--wallet", "")
  let session_id = get_session_flag(args, "--session", "")
  if wallet_name == "" || session_id == "" {
    println("Error: --wallet and --session are required")
    return
  }
  let store = persist.load_session_store()
  match store.get_session(session_id) {
    Some(session) => {
      if session.wallet_name != wallet_name {
        println(
          "Error: Session '\{session_id}' does not belong to wallet '\{wallet_name}'",
        )
        return
      }
      match store.remove_session(session_id) {
        Ok(_) =>
          match persist.remove_session(session_id) {
            Ok(_) => {
              let now = @moonbitlang/core/env.now()
              let log = persist.load_audit_log()
              log.log_action(now, "session.revoked", Some(wallet_name), {
                "session_id": session_id,
              })
              ignore(persist.save_audit_log(log))
              println("Revoked session: \{session_id}")
              println("  Wallet: \{wallet_name}")
            }
            Err(e) => println("Error removing session file: \{e}")
          }
        Err(e) => println("Error: \{e}")
      }
    }
    None => println("Error: Session '\{session_id}' not found")
  }
}

///|
fn handle_session_cleanup(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let now = @moonbitlang/core/env.now()
  let store = persist.load_session_store()
  let expired = store.remove_expired_sessions(now)
  if expired.is_empty() {
    println("No expired sessions to clean up.")
  } else {
    let removed = persist.remove_expired_sessions(expired)
    let log = persist.load_audit_log()
    for id in removed {
      log.log_action(now, "session.expired", None, { "session_id": id })
    }
    ignore(persist.save_audit_log(log))
    println("Cleaned up \{removed.length()} expired session(s):")
    for id in removed {
      println("  - \{id}")
    }
  }
}

///|
fn handle_session_stats(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let wallet_name = get_session_flag(args, "--wallet", "")
  let store = persist.load_session_store()
  let sessions = store.list_sessions()
  if wallet_name != "" {
    let filtered : Array[@username/moonkey/storage.Session] = []
    for s in sessions {
      if s.wallet_name == wallet_name {
        filtered.push(s)
      }
    }
    let now = @moonbitlang/core/env.now()
    let active = filtered.filter(fn(s) -> Bool { !s.is_expired(now) })
    let expired = filtered.filter(fn(s) -> Bool { s.is_expired(now) })
    println("Session Statistics for '\{wallet_name}':")
    println("  Total sessions: \{filtered.length()}")
    println("  Active: \{active.length()}")
    println("  Expired: \{expired.length()}")
  } else {
    println("Session Statistics:")
    println("  Total sessions: \{sessions.length()}")
  }
}

///|
fn parse_expiration(duration : String) -> UInt64? {
  if duration == "" {
    return None
  }
  let now = @moonbitlang/core/env.now()
  let num_str = extract_number(duration)
  let num = match string_to_uint64(num_str) {
    Some(n) => n
    None => return None
  }
  let unit = extract_unit(duration)
  let seconds = match unit {
    "s" | "sec" | "second" | "seconds" => num
    "m" | "min" | "minute" | "minutes" => num * 60UL
    "h" | "hour" | "hours" => num * 3600UL
    "d" | "day" | "days" => num * 86400UL
    "w" | "week" | "weeks" => num * 604800UL
    _ => return None
  }
  Some(now + seconds)
}

///|
fn extract_number(s : String) -> String {
  let mut result = ""
  for c in s {
    let code = c.to_int()
    if code >= 48 && code <= 57 {
      result = result + c.to_string()
    } else {
      break
    }
  }
  result
}

///|
fn extract_unit(s : String) -> String {
  let num_len = extract_number(s).length()
  if num_len < s.length() {
    @username/moonkey/storage.substring(s, num_len, s.length())
  } else {
    ""
  }
}

///|
fn format_duration(seconds : UInt64) -> String {
  if seconds >= 604800UL {
    let weeks = seconds / 604800UL
    if weeks == 1UL {
      "1 week"
    } else {
      "\{weeks} weeks"
    }
  } else if seconds >= 86400UL {
    let days = seconds / 86400UL
    if days == 1UL {
      "1 day"
    } else {
      "\{days} days"
    }
  } else if seconds >= 3600UL {
    let hours = seconds / 3600UL
    if hours == 1UL {
      "1 hour"
    } else {
      "\{hours} hours"
    }
  } else if seconds >= 60UL {
    let mins = seconds / 60UL
    if mins == 1UL {
      "1 minute"
    } else {
      "\{mins} minutes"
    }
  } else if seconds == 1UL {
    "1 second"
  } else {
    "\{seconds} seconds"
  }
}

///|
fn string_to_uint64(s : String) -> UInt64? {
  if s.length() == 0 {
    return None
  }
  let mut result : UInt64 = 0UL
  for c in s {
    let code = c.to_int()
    if code >= 48 && code <= 57 {
      result = result * 10UL + (code - 48).to_uint64()
    } else {
      return None
    }
  }
  Some(result)
}

///|
fn has_flag(args : Array[String], flag : String) -> Bool {
  for arg in args {
    if arg == flag {
      return true
    }
  }
  false
}

///|
fn get_session_flag(args : Array[String], flag : String, default : String) -> String {
  let flag_len = flag.length()
  for i in 0..<args.length() {
    let arg = args[i]
    if arg.length() >= flag_len && arg[0:flag_len] == flag {
      if i + 1 < args.length() && !args[i + 1].has_prefix("--") {
        return args[i + 1]
      }
    }
  }
  default
}