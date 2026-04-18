///|
/// Audit command handler
pub fn handle_audit(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  if args.length() >= 3 {
    let subcmd = args[2]
    match subcmd {
      "cleanup" => handle_audit_cleanup(args, persist)
      _ => ()
    }
  }

  let log = persist.load_audit_log()
  let wallet_filter = get_audit_flag(args, "--wallet", "")
  let action_filter = get_audit_flag(args, "--type", "")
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
fn handle_audit_cleanup(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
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
}

///|
fn get_audit_flag(
  args : Array[String],
  flag : String,
  default : String,
) -> String {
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
