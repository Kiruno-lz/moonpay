///|
/// Entry point for moonkey CLI
fn main {
  println("MOONKEY - Privacy-First Crypto Wallet")
  println("")
  println("Usage:")
  println("  moonkey wallet create --name <name>")
  println("  moonkey wallet list")
  println("  moonkey session create --wallet <name> --permissions <perms>")
  println("  moonkey policy create --name <name> --source <policy>")
  println("  moonkey tx send --wallet <name> --to <addr> --amount <amount>")
  println("")
  println("Session Permissions:")
  println("  spend:max=1.0       Max single transaction (ETH)")
  println("  spend:daily=10.0     Daily limit (ETH)")
  println("")
  println("Policy Syntax:")
  println("  when amount > 1.0 ETH")
  println("  and recipient not in [0x123...]")
  println("  allow")
}
