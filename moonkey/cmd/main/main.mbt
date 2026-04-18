///|
fn main {
  let args = @moonbitlang/core/env.args()
  if args.length() < 2 {
    print_help()
    return
  }

  let data_dir = get_data_dir()
  let persist = @username/moonkey/storage.Persistence::new(data_dir)

  match persist.init() {
    Ok(_) => ignore(persist)
    Err(e) => {
      println("Error initializing storage: \{e}")
      return
    }
  }

  let cmd = args[1]

  match cmd {
    "wallet" => handle_wallet(args, persist)
    "session" => handle_session(args, persist)
    "policy" => handle_policy(args)
    "tx" => handle_tx(args, persist)
    "audit" => handle_audit(args, persist)
    "agent" => handle_agent(args, persist)
    _ => {
      println("Unknown command: \{cmd}")
      print_help()
    }
  }
}

///|
fn get_data_dir() -> String {
  let home = @moonbitlang/core/env.get_env_var("HOME")
  match home {
    Some(h) => "\{h}/.moonkey"
    None => ".moonkey"
  }
}

///|
fn handle_wallet(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  if args.length() < 3 {
    println("Usage: moonkey wallet create --name <name> [--chain <chain>]")
    println("       moonkey wallet list")
    println("       moonkey wallet delete --name <name>")
    return
  }

  let subcmd = args[2]
  match subcmd {
    "create" => {
      let name = get_flag(args, "--name", "")
      if name == "" {
        println("Error: --name is required")
        return
      }
      let chain = get_flag(args, "--chain", "ethereum")
      let now = @moonbitlang/core/env.now()
      let wallet = @username/moonkey/storage.Wallet::{
        name,
        address: generate_address(),
        chain,
        created_at: now,
      }
      let store = persist.load_wallet_store()
      match store.add_wallet(wallet) {
        Ok(_) =>
          match persist.save_wallet(wallet) {
            Ok(_) => {
              let log = persist.load_audit_log()
              log.log_action(now, "wallet.created", Some(name), {
                "chain": chain,
                "address": wallet.address,
              })
              ignore(persist.save_audit_log(log))
              println("Created wallet: \{wallet.name}")
              println("  Address: \{wallet.address}")
              println("  Chain: \{chain}")
            }
            Err(e) => println("Error saving wallet: \{e}")
          }
        Err(e) => println("Error: \{e}")
      }
    }
    "import" => {
      let name = get_flag(args, "--name", "")
      let address = get_flag(args, "--address", "")
      if name == "" {
        println("Error: --name is required")
        return
      }
      if address == "" {
        println("Error: --address is required")
        return
      }
      if !is_valid_eth_address(address) {
        println("Error: Invalid Ethereum address format")
        return
      }
      let chain = get_flag(args, "--chain", "ethereum")
      let now = @moonbitlang/core/env.now()
      let wallet = @username/moonkey/storage.Wallet::{
        name,
        address,
        chain,
        created_at: now,
      }
      let store = persist.load_wallet_store()
      match store.add_wallet(wallet) {
        Ok(_) =>
          match persist.save_wallet(wallet) {
            Ok(_) => {
              let log = persist.load_audit_log()
              log.log_action(now, "wallet.imported", Some(name), {
                "chain": chain,
                "address": address,
              })
              ignore(persist.save_audit_log(log))
              println("Imported wallet: \{wallet.name}")
              println("  Address: \{wallet.address}")
              println("  Chain: \{chain}")
            }
            Err(e) => println("Error saving wallet: \{e}")
          }
        Err(e) => println("Error: \{e}")
      }
    }
    "list" => {
      let store = persist.load_wallet_store()
      let wallets = store.list_wallets()
      if wallets.length() == 0 {
        println("No wallets found.")
        println("  (Use 'moonkey wallet create --name <name>' to create one)")
      } else {
        println("Wallets:")
        for wallet in wallets {
          println("  - \{wallet.name}")
          println("    Address: \{wallet.address}")
          println("    Chain: \{wallet.chain}")
        }
      }
    }
    "delete" => {
      let name = get_flag(args, "--name", "")
      if name == "" {
        println("Error: --name is required")
        return
      }
      let store = persist.load_wallet_store()
      match store.remove_wallet(name) {
        Ok(_) =>
          match persist.remove_wallet(name) {
            Ok(_) => println("Deleted wallet: \{name}")
            Err(e) =>
              println(
                "Warning: Removed from store but failed to delete file: \{e}",
              )
          }
        Err(e) => println("Error: \{e}")
      }
    }
    _ => println("Unknown wallet command: \{subcmd}")
  }
}

///|
fn handle_session(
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
    "create" => {
      let wallet_name = get_flag(args, "--wallet", "")
      if wallet_name == "" {
        println("Error: --wallet is required")
        return
      }
      let perms_str = get_flag(args, "--permissions", "")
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

      let expires_at = parse_expiration(get_flag(args, "--expires", ""))
      let id = generate_session_id()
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
    "list" => {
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
    "revoke" => {
      let wallet_name = get_flag(args, "--wallet", "")
      let session_id = get_flag(args, "--session", "")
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
    "cleanup" => {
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
    "stats" => {
      let wallet_name = get_flag(args, "--wallet", "")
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
    _ => println("Unknown session command: \{subcmd}")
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
fn handle_policy(_args : Array[String]) -> Unit {
  println("Policy management not yet implemented")
  println("")
  println("Policy Syntax:")
  println("  when amount > 1.0 ETH")
  println("  and recipient not in [0x123...]")
  println("  allow")
}

///|
fn handle_tx(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  if args.length() < 3 {
    println(
      "Usage: moonkey tx send --wallet <name> --to <addr> --amount <amount>",
    )
    return
  }

  let subcmd = args[2]
  match subcmd {
    "send" => {
      let wallet_name = get_flag(args, "--wallet", "")
      let to = get_flag(args, "--to", "")
      let amount = get_flag(args, "--amount", "")

      if wallet_name == "" || to == "" || amount == "" {
        println("Error: --wallet, --to, and --amount are required")
        return
      }

      let wallet_store = persist.load_wallet_store()
      match wallet_store.get_wallet(wallet_name) {
        Some(wallet) => {
          let now = @moonbitlang/core/env.now()
          let log = persist.load_audit_log()
          log.log_action(now, "tx.signed", Some(wallet_name), {
            "to": to,
            "amount": amount,
            "from": wallet.address,
          })
          ignore(persist.save_audit_log(log))
          println("Sending \{amount} from \{wallet_name} to \{to}")
          println("  From: \{wallet.address}")
          println("  To: \{to}")
          println("(Transaction simulation - not actually sent)")
        }
        None => println("Error: Wallet '\{wallet_name}' not found")
      }
    }
    _ => println("Unknown tx command: \{subcmd}")
  }
}

///|
fn handle_audit(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  if args.length() >= 3 {
    let subcmd = args[2]
    match subcmd {
      "cleanup" => {
        let log = persist.load_audit_log()
        let invalid_removed = log.remove_invalid_entries()
        let duplicates_removed = log.compact()
        match persist.save_audit_log(log) {
          Ok(_) => {
            println("Audit log cleaned up:")
            if invalid_removed > 0 {
              println("  - Removed \{invalid_removed} invalid entry(ies)")
            }
            if duplicates_removed > 0 {
              println("  - Removed \{duplicates_removed} duplicate(s)")
            }
            if invalid_removed == 0 && duplicates_removed == 0 {
              println("  No cleanup needed")
            }
          }
          Err(e) => println("Error saving audit log: \{e}")
        }
        return
      }
      _ => ()
    }
  }

  let log = persist.load_audit_log()
  let wallet_filter = get_flag(args, "--wallet", "")
  let action_filter = get_flag(args, "--type", "")
  let entries = log.get_entries()
  let mut filtered = entries
  if wallet_filter != "" {
    filtered = filtered.filter(fn(entry) -> Bool {
      match entry.wallet {
        Some(w) => w == wallet_filter
        None => false
      }
    })
  }
  if action_filter != "" {
    filtered = filtered.filter(fn(entry) -> Bool {
      entry.action.has_prefix(action_filter)
    })
  }
  let display_entries = filtered
  if display_entries.length() == 0 {
    println("Audit Log:")
    println("  (No entries found)")
    if wallet_filter != "" || action_filter != "" {
      println("  Filters: wallet=\{wallet_filter}, type=\{action_filter}")
    }
  } else {
    println("Audit Log:")
    if wallet_filter != "" || action_filter != "" {
      println("  (Filtered: wallet=\{wallet_filter}, type=\{action_filter})")
    }
    for entry in display_entries {
      println("  [\{entry.timestamp}] \{entry.action}")
      match entry.wallet {
        Some(w) => println("    Wallet: \{w}")
        None => println("")
      }
      for kv in entry.details {
        println("    \{kv.0}: \{kv.1}")
      }
    }
  }
}

///|
fn get_flag(args : Array[String], flag : String, default : String) -> String {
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

///|
fn generate_address() -> String {
  // WARNING: This is NOT cryptographically secure.
  // For production, use secp256k1 key derivation via C FFI.
  let hex_chars = "0123456789abcdef"
  let seed = mix_entropy(@moonbitlang/core/env.now())
  let mut addr = "0x"
  let mut state = seed
  for i = 0; i < 40; i = i + 1 {
    state = lcg_next(state)
    let idx = (state & 15UL).to_int()
    addr = "\{addr}\{hex_chars[idx]}"
  }
  addr
}

///|
fn is_valid_eth_address(addr : String) -> Bool {
  let len = addr.length()
  if len != 42 {
    return false
  }
  if len > 0 {
    if addr[0].to_int() != 48 || addr[1].to_int() != 120 {
      return false
    }
  }
  for i in 2..<len {
    let code = addr[i].to_int()
    if !((code >= 48 && code <= 57) ||
      (code >= 97 && code <= 102) ||
      (code >= 65 && code <= 70)) {
      return false
    }
  }
  true
}

///|
fn generate_session_id() -> String {
  // WARNING: For production, use HMAC-based session token generation.
  let chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
  let seed = mix_entropy(@moonbitlang/core/env.now())
  let mut id = ""
  let mut state = seed
  let char_count = chars.length()
  for i = 0; i < 32; i = i + 1 {
    state = lcg_next(state)
    let idx = ((state & 63UL) % char_count.to_uint64()).to_int()
    id = "\{id}\{chars[idx]}"
  }
  id
}

///|
/// Simple entropy mixing using hash-like operations
fn mix_entropy(base : UInt64) -> UInt64 {
  let mut h = base
  h = h ^ (h << 13)
  h = h ^ (h >> 7)
  h = h ^ (h << 17)
  let prime : UInt64 = 6364136223846793005UL
  h = h * prime
  h = h ^ (h >> 30)
  h
}

///|
/// Linear Congruential Generator for pseudo-random sequence
fn lcg_next(state : UInt64) -> UInt64 {
  // x_{n+1} = (a * x_n + c) mod m
  // Using parameters from Numerical Recipes
  let a : UInt64 = 1664525UL
  let c : UInt64 = 1013904223UL
  let m : UInt64 = 0xFFFFFFFFUL // 2^32
  (a * state + c) & m
}

///|
fn handle_agent(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  if args.length() < 3 {
    println("Usage: moonkey agent connect --session <id>")
    println(
      "       moonkey agent call --session <id> --method <method> [--param <key=value>]...",
    )
    println("")
    println("Agent Protocol - Connect an AI agent to a session")
    println("")
    println("Methods:")
    println("  balance              Get wallet balance")
    println("  transactions         Get transaction history")
    println(
      "  send                 Send transaction (requires spend permission)",
    )
    println("")
    println("Examples:")
    println("  moonkey agent connect --session abc123...")
    println("  moonkey agent call --session abc123... --method balance")
    println(
      "  moonkey agent call --session abc123... --method send --param to=0x123 --param amount=0.5",
    )
    return
  }

  let subcmd = args[2]
  match subcmd {
    "connect" => {
      let session_id = get_flag(args, "--session", "")
      if session_id == "" {
        println("Error: --session is required")
        return
      }
      let now = @moonbitlang/core/env.now()
      let store = persist.load_session_store()
      match
        @username/moonkey/storage.AgentContext::authenticate(
          session_id, store, now,
        ) {
        Ok(ctx) => {
          println("Connected to session: \{session_id}")
          println("  Wallet: \{ctx.session.wallet_name}")
          println("  Permissions:")
          for p in ctx.session.permissions {
            println("    - \{p.to_string()}")
          }
          match ctx.session.expires_at {
            Some(_) =>
              match ctx.session.time_remaining(now) {
                Some(r) => println("  Expires in: \{format_duration(r)}")
                None => println("  Expired")
              }
            None => println("  Expires: never")
          }
          println("")
          println("Agent is ready. Use 'agent call' to execute operations.")
        }
        Err(response) => println("Failed to connect: \{response.to_string()}")
      }
    }
    "call" => {
      let session_id = get_flag(args, "--session", "")
      let op = get_flag(args, "--method", "")
      if session_id == "" || op == "" {
        println("Error: --session and --method are required")
        return
      }
      let now = @moonbitlang/core/env.now()
      let store = persist.load_session_store()
      match
        @username/moonkey/storage.AgentContext::authenticate(
          session_id, store, now,
        ) {
        Ok(ctx) => {
          let params : Map[String, String] = {}
          let param_strs = get_flag(args, "--param", "")
          if param_strs != "" {
            for pair in param_strs.split(",") {
              let kv_arr = pair.split("=").collect()
              if kv_arr.length() == 2 {
                ignore(params.set(kv_arr[0].to_string(), kv_arr[1].to_string()))
              }
            }
          }
          let request = @username/moonkey/storage.AgentRequest::new(
            session_id, op, params, now,
          )
          let response = ctx.execute(request, now)
          println("Response: \{response.to_string()}")
          if response.is_success() {
            let log = persist.load_audit_log()
            log.log_action(now, "agent.call", Some(ctx.session.wallet_name), {
              "session_id": session_id,
              "method": op,
              "status": "success",
            })
            ignore(persist.save_audit_log(log))
          }
        }
        Err(response) =>
          println("Failed to authenticate: \{response.to_string()}")
      }
    }
    _ => println("Unknown agent command: \{subcmd}")
  }
}

///|
fn print_help() -> Unit {
  println("MOONKEY - Privacy-First Crypto Wallet")
  println("")
  println("Usage:")
  println("  moonkey wallet create --name <name> [--chain <chain>]")
  println("  moonkey wallet list")
  println(
    "  moonkey wallet import --name <name> --address <address> [--chain <chain>]",
  )
  println(
    "  moonkey session create --wallet <name> --permissions <perms> [--expires <duration>]",
  )
  println("  moonkey session list [--all]")
  println("  moonkey session revoke --wallet <name> --session <id>")
  println("  moonkey session cleanup")
  println("  moonkey session stats [--wallet <name>]")
  println("  moonkey agent connect --session <id>")
  println(
    "  moonkey agent call --session <id> --method <method> [--param <key=value>]",
  )
  println("  moonkey policy create --name <name> --source <policy>")
  println("  moonkey tx send --wallet <name> --to <addr> --amount <amount>")
  println("  moonkey audit")
  println("  moonkey audit cleanup")
  println("")
  println("Session Permissions:")
  println("  view_balance              View wallet balance")
  println("  view_transactions         View transaction history")
  println("  spend:max=1.0            Max single transaction (ETH)")
  println("  spend:daily=10.0         Daily limit (ETH)")
  println("")
  println("Session Expiration:")
  println("  --expires <duration>      Set session expiration")
  println("    Examples: 1h, 30m, 7d, 2w (hours, minutes, days, weeks)")
  println("")
  println("Policy Syntax:")
  println("  when amount > 1.0 ETH")
  println("  and recipient not in [0x123...]")
  println("  allow")
}
