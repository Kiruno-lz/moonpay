# MOONKEY — Privacy-First Crypto Wallet

## 1. Concept & Vision

MOONKEY 是一个面向 AI Agent 时代的高性能加密钱包。它将传统加密钱包的安全性、隐私性与现代 agent 工作流的需求相结合，通过自然语言策略配置实现交易自动化和审计追溯。

**核心理念**: 你的密钥，你的数据，你的规则。

## 2. Design Principles

### 2.1 Privacy-First Architecture
- 所有数据本地存储，不上传任何敏感信息
- 零知识证明架构，支持隐私交易
- 端到端加密的钱包备份

### 2.2 Agent-Native Design
- Session Key 机制：细粒度授权第三方 agent
- 策略即代码：使用自然语言描述交易规则
- 可组合的权限模型

### 2.3 Performance
- MoonBit 原生编译，无 VM 开销
- 增量计算和缓存策略
- 异步 I/O 操作

### 2.4 Auditability
- 不可篡改的交易日志
- 策略执行记录
- 完整的审计轨迹

## 3. Core Features

### 3.1 钱包管理
```
moonkey wallet create [--name <name>] [--algo secp256k1|ed25519]
moonkey wallet import [--name <name>] [--key <private_key_hex>]
moonkey wallet export [--name <name>]
moonkey wallet list
moonkey wallet balance [--name <name>]
```

### 3.2 Session Key 系统
```
moonkey session create --wallet <name> [--expires <duration>] [--permissions <permissions>]
moonkey session list --wallet <name>
moonkey session revoke --wallet <name> --session <session_id>
moonkey agent connect --wallet <name> --session <session_id>
```

**Session Key 权限模型**:
```
permissions:
  - spend:max=1.0 ETH  # 最大单次转账
  - spend:daily=10.0 ETH  # 每日限额
  - call:uniswap-v3:swap  # 允许调用特定合约
  - call:custom:0x...:*  # 允许调用任意合约方法
```

### 3.3 交易管理
```
moonkey tx send --wallet <name> --to <address> --amount <amount> [--token <token>]
moonkey tx sign --wallet <name> --tx <tx_file>
moonkey tx broadcast --tx <tx_file>
moonkey tx history --wallet <name> [--from <date>] [--to <date>]
```

### 3.4 策略引擎
```
moonkey policy create --name <name> --file <policy.txt>
moonkey policy validate --file <policy.txt>
moonkey policy attach --wallet <name> --policy <policy_name>
moonkey policy list
```

**策略配置语法** (BNF-like):
```bnf
policy      ::= header? conditions* actions*
header      ::= "when" condition
conditions  ::= condition ("and" | "or" | "not") condition
condition   ::= field operator value
field       ::= "amount" | "recipient" | "time" | "gas_price" | "token"
operator    ::= ">" | "<" | "==" | "!=" | "contains" | "matches"
value       ::= string | number | regex | time_range
actions     ::= "allow" | "deny" | "require" field

// 示例策略:
when amount > 1.0 ETH
and recipient not in [0x123..., 0x456...]
and time between 09:00-17:00
allow with gas_price < 50 gwei

when token == USDT
and amount > 10000
require 2fa_confirmation

when recipient matches ^0x[a-f0-9]{40}$
deny with reason "Suspicious recipient format"
```

### 3.5 审计系统
```
moonkey audit log --wallet <name> [--type <event_type>]
moonkey audit export --wallet <name> --format json|csv [--from <date>]
moonkey audit verify --wallet <name> [--height <block>]
```

**审计事件类型**:
- `wallet.created` - 钱包创建
- `wallet.unlocked` - 钱包解锁
- `session.created` - Session Key 创建
- `session.used` - Session Key 使用
- `tx.signed` - 交易签名
- `tx.broadcast` - 交易广播
- `tx.confirmed` - 交易确认
- `policy.triggered` - 策略触发
- `policy.denied` - 策略拒绝

## 4. Architecture

### 4.1 模块结构
```
moonkey/
├── moon.mod.json
├── cmd/
│   └── moonkey/           # CLI 入口
│       └── main.mbt
├── wallet/                # 钱包核心
│   ├── keyring.mbt        # 密钥管理
│   ├── storage.mbt        # 本地存储
│   └── session.mbt        # Session Key
├── crypto/                # 密码学
│   ├── secp256k1.mbt      # 椭圆曲线
│   ├── ed25519.mbt         # EdDSA
│   ├── aes.mbt             # 对称加密
│   └── kdf.mbt            # 密钥派生
├── tx/                    # 交易
│   ├── builder.mbt        # 交易构建
│   ├── signer.mbt         # 签名
│   └── ethereum.mbt       # EVM 支持
├── policy/                # 策略引擎
│   ├── parser.mbt          # 策略解析
│   ├── evaluator.mbt      # 策略执行
│   └── compiler.mbt       # 策略编译
├── audit/                 # 审计系统
│   ├── logger.mbt         # 事件记录
│   ├── verifier.mbt       # 完整性验证
│   └── exporter.mbt       # 导出工具
└── agent/                 # Agent 协议
    ├── protocol.mbt       # Agent 通信协议
    └── transport.mbt      # 传输层
```

### 4.2 数据模型

**Wallet**:
```moonbit
pub struct Wallet {
  id: String,
  name: String,
  algo: KeyAlgo,
  public_key: Bytes,
  created_at: Int64,
  metadata: Map[String, String],
}
```

**SessionKey**:
```moonbit
pub struct SessionKey {
  id: String,
  wallet_id: String,
  permissions: Permissions,
  expires_at: Int64?,
  created_at: Int64,
  usage_count: UInt64,
  last_used: Int64?,
}
```

**AuditEvent**:
```moonbit
pub struct AuditEvent {
  id: String,
  wallet_id: String,
  event_type: EventType,
  timestamp: Int64,
  data: Map[String, Value],
  signature: Bytes,
}
```

**Transaction**:
```moonbit
pub struct Transaction {
  id: String,
  chain_id: UInt64,
  from: Address,
  to: Address?,
  value: UInt256,
  data: Bytes,
  gas_limit: UInt64,
  max_fee_per_gas: UInt256?,
  nonce: UInt64,
  signature: Bytes?,
  hash: Bytes?,
}
```

### 4.3 存储层

**SQLite 本地存储**:
- `wallets.db` - 钱包元数据
- `sessions.db` - Session Key
- `audit.db` - 审计日志
- `keystore/` - 加密的私钥存储

**加密方案**:
- 主密钥由用户密码派生 (Argon2id)
- 私钥使用 AES-256-GCM 加密存储
- 数据库使用 SQLCipher 或应用层加密

## 5. Security Model

### 5.1 密钥隔离
- 内存中私钥明文仅在签名时存在
- 使用后立即清零内存
- 支持硬件安全模块 (HSM) 集成

### 5.2 Session Key 限制
- 时间限制：自动过期
- 额度限制：可设置最大金额
- 范围限制：仅允许特定合约/方法调用
- 频率限制：防止滥用

### 5.3 审计不可篡改性
- 每个事件使用前一个事件的 hash 作为 chain
- 使用 HMAC 防止外部篡改
- 支持导出到外部存储进行备份

## 6. Technical Specifications

### 6.1 密码学依赖
- **椭圆曲线**: secp256k1, ed25519 (C 绑定或 WASM)
- **哈希**: Keccak256, SHA-256, SHA-512
- **对称加密**: AES-256-GCM
- **密钥派生**: Argon2id, PBKDF2

### 6.2 链支持 (Phase 1)
- Ethereum / EVM chains
- 扩展架构支持其他链

### 6.3 性能目标
- 钱包创建: < 100ms
- 签名操作: < 50ms
- 策略验证: < 10ms
- 冷启动: < 500ms

## 7. CLI UX

### 7.1 命令结构
```
moonkey <command> <subcommand> [options]
```

### 7.2 输出格式
- 默认: 人类可读
- `--json`: JSON 输出 (便于脚本集成)
- `--quiet`: 仅错误输出
- `--verbose`: 详细调试信息

### 7.3 交互式模式
```
moonkey interactive
> wallet list
> balance --wallet main
> send --to 0x... --amount 1.0
```

## 8. Extension Points

### 8.1 插件系统
```moonkey
moonkey plugin install <plugin_name>
moonkey plugin list
moonkey plugin enable <plugin_name>
```

### 8.2 自定义链支持
```moonkey
moonkey chain add --name <name> --rpc <url> --chain-id <id>
```

## 9. Success Metrics

- [ ] 冷启动时间 < 500ms
- [ ] 签名操作 < 50ms
- [ ] 策略解析 < 10ms
- [ ] 零外部依赖的数据存储
- [ ] 100% 审计日志完整性
- [ ] CLI 命令覆盖率 > 95%
