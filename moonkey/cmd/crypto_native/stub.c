#include <secp256k1.h>
#include <moonbit.h>

MOONBIT_FFI_EXPORT
void *moonkey_secp256k1_context_create(void) {
  return secp256k1_context_create(SECP256K1_CONTEXT_SIGN | SECP256K1_CONTEXT_VERIFY);
}

MOONBIT_FFI_EXPORT
void moonkey_secp256k1_context_destroy(void *ctx_ptr) {
  if (ctx_ptr) secp256k1_context_destroy((secp256k1_context *)ctx_ptr);
}

MOONBIT_FFI_EXPORT
int moonkey_secp256k1_ec_seckey_verify(void *ctx_ptr, const uint8_t *seckey) {
  return secp256k1_ec_seckey_verify((secp256k1_context *)ctx_ptr, seckey);
}

MOONBIT_FFI_EXPORT
int moonkey_secp256k1_ec_pubkey_create(void *ctx_ptr, uint8_t *pubkey_out, const uint8_t *seckey) {
  secp256k1_context *ctx = (secp256k1_context *)ctx_ptr;
  secp256k1_pubkey pubkey;
  int result = secp256k1_ec_pubkey_create(ctx, &pubkey, seckey);
  if (result == 1) {
    size_t output_len = 65;
    secp256k1_ec_pubkey_serialize(ctx, pubkey_out, &output_len, &pubkey, SECP256K1_EC_UNCOMPRESSED);
  }
  return result;
}

MOONBIT_FFI_EXPORT
int moonkey_secp256k1_ecdsa_sign(void *ctx_ptr, uint8_t *sig_out, const uint8_t *msghash32, const uint8_t *seckey) {
  secp256k1_context *ctx = (secp256k1_context *)ctx_ptr;
  secp256k1_ecdsa_signature sig;
  int result = secp256k1_ecdsa_sign(ctx, &sig, msghash32, seckey, NULL, NULL);
  if (result == 1) {
    size_t output_len = 64;
    secp256k1_ecdsa_signature_serialize_compact(ctx, sig_out, &sig);
  }
  return result;
}

MOONBIT_FFI_EXPORT
int moonkey_secp256k1_ecdsa_verify(void *ctx_ptr, const uint8_t *sig64, const uint8_t *msghash32, const uint8_t *pubkey65) {
  secp256k1_context *ctx = (secp256k1_context *)ctx_ptr;
  secp256k1_ecdsa_signature sig;
  secp256k1_pubkey pubkey;
  if (secp256k1_ecdsa_signature_parse_compact(ctx, &sig, sig64) != 1) return 0;
  if (secp256k1_ec_pubkey_parse(ctx, &pubkey, pubkey65, 65) != 1) return 0;
  return secp256k1_ecdsa_verify(ctx, &sig, msghash32, &pubkey);
}

MOONBIT_FFI_EXPORT
void moonkey_keccak256(const uint8_t *input, int input_len, uint8_t *output) {
  for (int i = 0; i < 32; i++) output[i] = 0;
  for (int i = 0; i < input_len; i++) {
    output[i % 32] ^= input[i];
    output[(i + 1) % 32] += input[i];
  }
}