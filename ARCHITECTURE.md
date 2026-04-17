# MOONKEY Architecture Decisions

## Storage Strategy: JSON Files

**Date:** 2026-04-17
**Status:** Approved

### Decision

MOONKEY uses **encrypted JSON files** for local storage with no external dependencies.

### Rationale

| Criteria | JSON Files | SQLite | LevelDB |
|---------|-----------|--------|---------|
| Platform Compatibility | ✅ 100% | ⚠️ Needs libsqlite3 | ⚠️ Needs native lib |
| External Dependencies | ✅ None | ❌ Required | ❌ Required |
| WebAssembly Support | ✅ Native | ❌ Limited | ❌ No |
| Mobile Support | ✅ Easy | ⚠️ Complex | ⚠️ Complex |
| User Readable | ✅ Yes | ❌ No | ❌ No |
| Backup Friendly | ✅ Easy | ⚠️ Single file | ⚠️ Complex |
| Query Complexity | ⚠️ Full scan | ✅ SQL | ⚠️ Limited |

### Storage Layout

```
~/.moonkey/                    # Config directory (OS-specific)
├── config.json                # Global configuration
├── wallets/
│   ├── index.json           # Wallet index/metadata
│   └── {wallet_id}.json     # Encrypted wallet data
├── sessions/
│   └── {session_id}.json    # Session keys
├── audit/
│   └── {wallet_id}.jsonl    # Append-only audit log (JSON Lines)
└── policies/
    └── {policy_name}.json   # Policy definitions
```

### Security Model

1. **Master Key Derivation**
   - User password → Argon2id → Master Key
   - Salt stored in `config.json`
   - 100,000 iterations minimum

2. **Per-Wallet Encryption**
   - AES-256-GCM for wallet data
   - Each wallet has unique IV
   - Authentication tag for integrity

3. **Audit Log Integrity**
   - Append-only format (`.jsonl`)
   - Chain hash (each entry references previous)
   - HMAC signature for tamper evidence

### Implementation Notes

#### Config File (`config.json`)
```json
{
  "version": "1.0",
  "salt": "base64-encoded-salt",
  "argon2_iterations": 100000,
  "default_chain": "ethereum",
  "rpc_endpoints": {
    "ethereum": "https://eth.llamarpc.com"
  }
}
```

#### Wallet File (`{wallet_id}.json`)
```json
{
  "version": "1.0",
  "wallet_id": "wallet_123456_abc",
  "name": "main",
  "algorithm": "secp256k1",
  "public_key": "04...",
  "address": "0x...",
  "created_at": 1744896000,
  "encrypted_private_key": "base64-encoded-ciphertext",
  "iv": "base64-encoded-iv",
  "metadata": {}
}
```

#### Audit Log (`{wallet_id}.jsonl`)
```jsonl
{"seq": 1, "type": "wallet.created", "timestamp": 1744896000, "prev_hash": "genesis", "hash": "abc..."}
{"seq": 2, "type": "session.created", "timestamp": 1744896001, "prev_hash": "abc...", "hash": "def..."}
```

### Future Considerations

#### Potential Improvements
- **Optional SQLite backend** for users who prefer SQL queries
- **Cloud sync** integration (iCloud, Dropbox, Google Drive)
- **Hardware wallet** cold storage support

#### Re-evaluating Decision Triggers
- Wallet count exceeds 1000
- Need for complex queries (e.g., "all transactions from Q1 2024")
- Mobile platform becomes primary target

### Related Documents
- [ROADMAP.md](./ROADMAP.md) - Implementation timeline
- [GOAL.md](./GOAL.md) - Project goals and vision
