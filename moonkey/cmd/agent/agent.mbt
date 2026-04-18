///|
/// Agent command handler
pub fn handle_agent(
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
    return
  }

  let subcmd = args[2]
  match subcmd {
    "connect" => handle_agent_connect(args, persist)
    "call" => handle_agent_call(args, persist)
    _ => println("Unknown agent command: \{subcmd}")
  }
}

///|
fn handle_agent_connect(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let session_id = get_agent_flag(args, "--session", "")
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

///|
fn handle_agent_call(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let session_id = get_agent_flag(args, "--session", "")
  let op = get_agent_flag(args, "--method", "")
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
      let param_strs = get_agent_flag(args, "--param", "")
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
fn get_agent_flag(args : Array[String], flag : String, default : String) -> String {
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