///|
/// Wallet command handler
pub fn handle_wallet(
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
    "create" => handle_wallet_create(args, persist)
    "import" => handle_wallet_import(args, persist)
    "list" => handle_wallet_list(args, persist)
    "delete" => handle_wallet_delete(args, persist)
    _ => println("Unknown wallet command: \{subcmd}")
  }
}

///|
fn handle_wallet_create(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let name = get_wallet_flag(args, "--name", "")
  if name == "" {
    println("Error: --name is required")
    return
  }
  let chain = get_wallet_flag(args, "--chain", "ethereum")
  let now = @moonbitlang/core/env.now()
  let wallet = @username/moonkey/storage.Wallet::{
    name,
    address: @username/moonkey/cmd/crypto.generate_address(),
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

///|
fn handle_wallet_import(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let name = get_wallet_flag(args, "--name", "")
  let address = get_wallet_flag(args, "--address", "")
  if name == "" {
    println("Error: --name is required")
    return
  }
  if address == "" {
    println("Error: --address is required")
    return
  }
  if !@username/moonkey/cmd/crypto.is_valid_eth_address(address) {
    println("Error: Invalid Ethereum address format")
    return
  }
  let chain = get_wallet_flag(args, "--chain", "ethereum")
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

///|
fn handle_wallet_list(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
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

///|
fn handle_wallet_delete(
  args : Array[String],
  persist : @username/moonkey/storage.Persistence,
) -> Unit {
  let name = get_wallet_flag(args, "--name", "")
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

///|
fn get_wallet_flag(args : Array[String], flag : String, default : String) -> String {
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