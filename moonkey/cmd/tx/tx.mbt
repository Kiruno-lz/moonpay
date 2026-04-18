///|
/// Transaction command handler
pub fn handle_tx(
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
    "send" => handle_tx_send(args, persist)
    _ => println("Unknown tx command: \{subcmd}")
  }
}

///|
fn handle_tx_send(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let wallet_name = get_tx_flag(args, "--wallet", "")
  let to = get_tx_flag(args, "--to", "")
  let amount = get_tx_flag(args, "--amount", "")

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
      println("")
      println("TODO: Implement real transaction signing with secp256k1")
    }
    None => println("Error: Wallet '\{wallet_name}' not found")
  }
}

///|
fn get_tx_flag(args : Array[String], flag : String, default : String) -> String {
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
