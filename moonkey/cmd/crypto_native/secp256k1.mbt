///|
/// FFI declarations for libsecp256k1 (native only)

///|
#external
type Secp256k1Context

///|
pub extern "c" fn secp256k1_context_create() -> Secp256k1Context = "moonkey_secp256k1_context_create"

///|
extern "c" fn secp256k1_context_destroy(ctx : Secp256k1Context) = "moonkey_secp256k1_context_destroy"

///|
#borrow(ctx)
extern "c" fn secp256k1_ec_seckey_verify(ctx : Secp256k1Context, seckey : Bytes) -> Int = "moonkey_secp256k1_ec_seckey_verify"

///|
#borrow(ctx)
extern "c" fn secp256k1_ec_pubkey_create(ctx : Secp256k1Context, pubkey_out : Bytes, seckey : Bytes) -> Int = "moonkey_secp256k1_ec_pubkey_create"

///|
#borrow(ctx)
extern "c" fn secp256k1_ecdsa_sign(
  ctx : Secp256k1Context,
  sig_out : Bytes,
  msghash32 : Bytes,
  seckey : Bytes,
) -> Int = "moonkey_secp256k1_ecdsa_sign"

///|
#borrow(ctx)
extern "c" fn secp256k1_ecdsa_verify(
  ctx : Secp256k1Context,
  sig64 : Bytes,
  msghash32 : Bytes,
  pubkey65 : Bytes,
) -> Int = "moonkey_secp256k1_ecdsa_verify"

///|
extern "c" fn keccak256(input : Bytes, output : Bytes) = "moonkey_keccak256"