# MOONKEY Roadmap

## Progress Summary (Last Updated: 2026-04-17)

### Phase 1: Foundation (Core Wallet) - IN PROGRESS ~60%

#### 1.1 Project Setup - DONE
- [x] 初始化 MoonBit 项目结构
- [x] 配置 moon.mod.json 和依赖
- [x] 设置构建流水线
- [x] 编写基础 README 和文档

#### 1.2 密码学基础库 - Stub
- [x] secp256k1 椭圆曲线实现 (stub)
- [x] ed25519 签名方案 (stub)
- [x] AES-256-GCM 对称加密 (stub)
- [x] Keccak256 / SHA-256 哈希 (stub)
- [ ] Argon2id 密钥派生 (TODO)

#### 1.3 密钥管理 - Partial
- [x] KeyPair 生成
- [x] 私钥加密存储 (AES-256-GCM) - stub
- [ ] 密钥导入/导出 (TODO)
- [ ] 内存安全处理 (secure wipe) (TODO)

#### 1.4 钱包核心 - DONE
- [x] Wallet 数据结构
- [x] 钱包创建命令 (`wallet create`)
- [x] 钱包列表命令 (`wallet list`)
- [x] 钱包删除命令 (`wallet delete`)
- [ ] 钱包导入命令 (TODO)
- [ ] 余额查询 (ETH) (TODO)

#### 1.5 本地存储 - Partial (Stub)
- [x] Persistence 模块结构
- [x] Wallet/Session/AuditLog 数据结构
- [x] 权限解析器 (Permission parser)
- [ ] 完整文件 I/O 持久化 (Stub - 内存存储)
- [ ] 数据迁移机制

**Milestone**: Phase 1 完成时，用户可以创建钱包、导入密钥、查询余额。

---

## Phase 2: Transaction Engine - Not Started

### 2.1 交易构建
- [ ] EVM 交易结构定义
- [ ] 交易序列化/反序列化
- [ ] gas 计算和估算
- [ ] 交易编码 (RLP)

### 2.2 签名和广播
- [ ] 交易签名 (secp256k1)
- [ ] 签名验证
- [ ] 交易序列化
- [ ] RPC 广播接口

### 2.3 多链支持
- [ ] Chain 配置管理
- [ ] 多链 RPC 客户端
- [ ] Chain-specific 交易处理

### 2.4 CLI 命令
```bash
moonkey tx send --wallet <name> --to <address> --amount <amount>  # DONE (simulation)
moonkey tx sign --wallet <name> --tx <file>                       # TODO
moonkey tx broadcast --tx <file>                                    # TODO
```

**Milestone**: Phase 2 完成时，用户可以发送 ETH 交易。

---

## Phase 3: Session Key System - In Progress ~20%

### 3.1 会话密钥设计
- [x] SessionKey 数据结构 (Session)
- [x] 权限模型定义 (Permission enum)
- [ ] 密钥生成算法

### 3.2 权限引擎
- [x] 权限解析器 (Permission::parse)
- [ ] 权限验证器
- [ ] 权限组合逻辑

### 3.3 会话管理
- [x] 会话创建 (`session create`)
- [x] 会话列表 (`session list`)
- [ ] 会话过期处理
- [ ] 会话撤销 (`session revoke`)
- [ ] 使用统计

### 3.4 Agent 协议
- [ ] 协议握手设计
- [ ] 会话认证流程
- [ ] 请求签名验证

### 3.5 CLI 命令
```bash
moonkey session create --wallet <name> [--expires <duration>] [--permissions <spec>]  # DONE
moonkey session list --wallet <name>                                                 # DONE
moonkey session revoke --wallet <name> --session <id>                                # TODO
moonkey agent connect --wallet <name> --session <id>                                  # TODO
```

**Milestone**: Phase 3 完成时，第三方 agent 可以通过受限的 Session Key 操作钱包。

---

## Phase 4: Policy Engine - Not Started

### 4.1 策略语法设计
- [ ] BNF 语法定义
- [ ] 词法分析器
- [ ] 语法分析器
- [ ] AST 表示

### 4.2 策略解析器
- [ ] 条件表达式解析
- [ ] 操作符支持
- [ ] 函数调用支持
- [ ] 错误报告

### 4.3 策略执行器
- [ ] 条件评估
- [ ] 动作执行
- [ ] 拒绝原因生成
- [ ] 缓存优化

### 4.4 内置函数
- [ ] 时间函数 (`now()`, `time_between()`)
- [ ] 金额函数 (`amount_eth()`, `amount_usd()`)
- [ ] 白名单函数 (`in_whitelist()`)
- [ ] 2FA 集成 (`require_2fa()`)

### 4.5 CLI 命令
```bash
moonkey policy create --name <name> --file <policy.txt>
moonkey policy validate --file <policy.txt>
moonkey policy attach --wallet <name> --policy <name>
moonkey policy list
```

**Milestone**: Phase 4 完成时，用户可以使用自然语言策略控制交易行为。

---

## Phase 5: Audit System - In Progress ~30%

### 5.1 事件定义
- [x] 事件类型枚举 (AuditEntry)
- [x] 事件数据结构 (timestamp, action, wallet, details)
- [x] 事件序列化

### 5.2 日志系统
- [x] 事件记录器 (AuditLog::log_action)
- [ ] Chain Hash (Merkle-like)
- [ ] 完整性验证
- [ ] 日志压缩

### 5.3 导出工具
- [ ] JSON 导出
- [ ] CSV 导出
- [ ] 过滤和查询
- [ ] 报告生成

### 5.4 验证器
- [ ] Chain 完整性检查
- [ ] 签名验证
- [ ] 时间戳验证
- [ ] 冲突检测

### 5.5 CLI 命令
```bash
moonkey audit  # DONE (显示日志)
moonkey audit log --wallet <name> [--type <event>]  # TODO
moonkey audit export --wallet <name> --format json|csv  # TODO
moonkey audit verify --wallet <name>  # TODO
```

**Milestone**: Phase 5 完成时，所有操作都有完整的不可篡改审计轨迹。

---

## Phase 6: UX & Polish - Not Started

### 6.1 CLI 增强
- [ ] 交互式模式
- [ ] 命令补全 (shell completion)
- [ ] 颜色输出
- [ ] 进度指示器

### 6.2 配置管理
- [ ] 配置文件 (~/.moonkey/config.toml)
- [ ] 环境变量支持
- [ ] 多环境配置

### 6.3 错误处理
- [ ] 统一错误类型
- [ ] 友好的错误消息
- [ ] 重试机制

### 6.4 文档
- [ ] 完整 CLI 文档
- [ ] API 参考
- [ ] 策略语法参考
- [ ] 安全最佳实践

---

## Phase 7: Advanced Features - Not Started

### 7.1 插件系统
- [ ] 插件接口定义
- [ ] 插件加载器
- [ ] 安全沙箱

### 7.2 隐私增强
- [ ] 零知识证明集成
- [ ] 隐私交易支持
- [ ] 混币协议

### 7.3 多签支持
- [ ] 多签钱包创建
- [ ] 多签交易签名
- [ ] 阈值签名

### 7.4 硬件钱包
- [ ] Ledger 集成
- [ ] Trezor 集成
- [ ] 通用 HSM 接口

---

## Implementation Order

```
Phase 1 (Foundation) - IN PROGRESS ~70%
├── 1.1 Project Setup - DONE
├── 1.2 Cryptography (stubs) - PARTIAL
│   ├── secp256k1 signing (stub, FFI ready but not integrated)
│   ├── keccak256 (simulated)
│   └── address generation (using LCG - not secure)
├── 1.3 Key Management - PARTIAL
├── 1.4 Wallet Core - DONE
├── 1.5 Storage - PARTIAL (stub)
└── 1.6 Architecture Refactoring - DONE (Phase 1.5 completed)

Phase 2 (Transactions) - NOT STARTED
├── 2.1 Transaction Builder
├── 2.2 Signing & Broadcast (secp256k1 stub)
├── 2.3 Multi-chain
└── 2.4 CLI Commands - PARTIAL (tx send is simulation)

Phase 3 (Session Keys) - IN PROGRESS ~40%
├── 3.1 Session Design - DONE
├── 3.2 Permission Engine - PARTIAL
├── 3.3 Session Management - PARTIAL
├── 3.4 Agent Protocol - PARTIAL
└── 3.5 CLI Commands - PARTIAL

Phase 4 (Policy Engine) - NOT STARTED

Phase 5 (Audit) - IN PROGRESS ~40%
├── 5.1 Event Definition - DONE
├── 5.2 Logger - DONE
├── 5.3 Exporter
└── 5.4 Verifier - PARTIAL

Phase 6 (Polish) - NOT STARTED

Phase 7 (Advanced) - NOT STARTED
```
Phase 1 (Foundation) - IN PROGRESS ~60%
├── 1.1 Project Setup - DONE
├── 1.2 Cryptography (stubs) - DONE
├── 1.3 Key Management - PARTIAL
├── 1.4 Wallet Core - DONE
└── 1.5 Storage - PARTIAL (stub)

Phase 2 (Transactions) - NOT STARTED
├── 2.1 Transaction Builder
├── 2.2 Signing & Broadcast
├── 2.3 Multi-chain
└── 2.4 CLI Commands

Phase 3 (Session Keys) - IN PROGRESS ~20%
├── 3.1 Session Design - DONE
├── 3.2 Permission Engine - PARTIAL
├── 3.3 Session Management - PARTIAL
├── 3.4 Agent Protocol
└── 3.5 CLI Commands - PARTIAL

Phase 4 (Policy Engine) - NOT STARTED
├── 4.1 Syntax Design
├── 4.2 Parser
├── 4.3 Evaluator
├── 4.4 Built-in Functions
└── 4.5 CLI Commands

Phase 5 (Audit) - IN PROGRESS ~30%
├── 5.1 Event Definition - DONE
├── 5.2 Logger - DONE
├── 5.3 Exporter
└── 5.4 Verifier - PARTIAL

Phase 6 (Polish) - NOT STARTED
├── 6.1 Interactive Mode
├── 6.2 Config Management
└── 6.3 Documentation

Phase 7 (Advanced) - NOT STARTED
```

---

## Known Issues

### Critical
1. **Persistence Stub**: `storage/persist.mbt` is a stub - data is NOT persisted to disk
   - Need to implement proper raise/try error handling for `@moonbitlang/x/fs` functions
   - Current implementation returns empty stores on load

2. **MoonBit Error Handling**: The `@moonbitlang/x/fs` package uses "raise" functions
   - Need to understand proper MoonBit error propagation pattern
   - `Result` vs `raise` vs `try-catch` syntax

3. **native-stub Lexing Error**: 在 `cmd/crypto/moon.pkg` 中使用 `native-stub` 配置时会导致 lexing error
   - 位置: position 81-82
   - 影响: 无法在同一个包中同时使用 wasm 和 native stub
   - 临时方案: 创建独立的 `cmd/crypto_native/` 包

### Technical Debt
1. **Unused `self` warnings**: Several `Persistence` methods have unused `self` parameters
2. **No unit tests**: No test coverage for storage or CLI modules
3. **Address generation**: Current `generate_address()` is not cryptographically secure

### Missing Features (Roadmap)
1. Real wallet import/export with private keys
2. Transaction signing with real secp256k1
3. RPC client for Ethereum
4. Session expiration handling
5. Policy engine parser and evaluator
6. Audit log chain hash verification

---

## Dependencies

### Phase 1 (Must have)
- `moonbitlang/core` - 标准库 (available)
- `moonbitlang/x` - Experimental packages (fs for file I/O)
- C FFI: secp256k1 library - 已安装 via brew (`/opt/homebrew/lib/libsecp256k1.dylib`)
- C FFI: ed25519 library (libsodium) - TODO
- SQLite (via C FFI or pure MoonBit implementation) - Using JSON files instead

### Phase 2+
- RPC client (HTTP/WebSocket) - TODO
- JSON parsing - Using custom parser for now

### Phase 3+
- 权限表达式解析 - PARTIAL (Permission::parse done)

### Phase 4+
- 正则表达式引擎 - TODO

---

## Risks & Mitigations

| Risk | Impact | Mitigation |
|------|--------|------------|
| C FFI complexity | High | 使用成熟的 C 库，预编译二进制；已创建 stub.c 绑定 libsecp256k1 |
| C FFI lexing issue | High | 使用独立包 `cmd/crypto_native` 隔离 native stub |
| 密码学漏洞 | Critical | 外部审计，测试覆盖 |
| 性能问题 | Medium | 性能测试，profiling |
| 存储迁移 | Medium | 版本化 schema，迁移脚本 |
| MoonBit 语法学习曲线 | High | 参考官方文档和示例 |
| Persistence not working | High | 使用 JSON 文件，简化错误处理 |

---

## Success Criteria

Each phase is complete when:
1. 所有 CLI 命令可用
2. 单元测试覆盖率 > 80%
3. `moon check` 无错误
4. `moon test` 全部通过
5. 安全审查通过 (Phase 1, 3)

---

## File Structure

```
moonkey/
├── moon.mod.json              # Module config (preferred-target: "native")
├── moon.pkg                   # Root package (empty)
├── moonkey.mbt               # Library stub
├── cmd/
│   ├── main/
│   │   ├── moon.pkg
│   │   └── main.mbt         # CLI entry point (~100行)
│   ├── wallet/
│   │   ├── moon.pkg
│   │   └── wallet.mbt       # handle_wallet
│   ├── session/
│   │   ├── moon.pkg
│   │   └── session.mbt      # handle_session
│   ├── tx/
│   │   ├── moon.pkg
│   │   └── tx.mbt           # handle_tx (stub)
│   ├── crypto/
│   │   ├── moon.pkg
│   │   ├── address.mbt      # 地址生成 (keccak256_simulate)
│   │   └── sign.mbt         # 签名 (stub)
│   ├── crypto_native/       # secp256k1 FFI (native only, not integrated)
│   │   ├── moon.mod.json
│   │   ├── moon.pkg
│   │   ├── stub.c           # C FFI bindings
│   │   └── secp256k1.mbt    # FFI declarations
│   ├── rpc/
│   │   ├── moon.pkg
│   │   └── eth_rpc.mbt      # JSON-RPC client (stub)
│   ├── agent/
│   │   ├── moon.pkg
│   │   └── agent.mbt        # handle_agent
│   ├── audit/
│   │   ├── moon.pkg
│   │   └── audit.mbt        # handle_audit
│   └── utils/
│       ├── moon.pkg
│       └── parse.mbt        # 参数解析
└── storage/
    ├── moon.pkg
    ├── storage.mbt          # Types: Wallet, Session, Permission, AuditLog
    └── persist.mbt          # Persistence layer (STUB - in-memory only)
```

---

## Changelog

### v0.1.2 (2026-04-19)
- **Phase 1.5 架构拆分完成**: 将单文件 main.mbt 拆分为多个子包
  - `cmd/wallet/` - 钱包处理
  - `cmd/session/` - Session处理
  - `cmd/tx/` - 交易处理
  - `cmd/crypto/` - 加密原语 (sign.mbt, address.mbt)
  - `cmd/rpc/` - JSON-RPC客户端
  - `cmd/agent/` - Agent协议
  - `cmd/audit/` - 审计日志
  - `cmd/utils/` - 通用工具

- **secp256k1 FFI基础设施**: 创建 `cmd/crypto_native/` 包
  - stub.c: C FFI 绑定 libsecp256k1
  - secp256k1.mbt: FFI 声明 (native target only)
  - 注意: 由于 moon.pkg 的 `native-stub` 配置存在 lexing 问题, 尚未完全集成

- **密码学改进**:
  - 修复 name collision: `keccak256` -> `keccak256_simulate`
  - 实现 `sign_transaction`, `verify_signature`, `public_key_from_private` 接口
  - 简化 sign.mbt 为 stub 实现, 预留真实签名接口

- **moon.mod.json**: 添加 `preferred-target: "native"`

- **测试**: 69/69 tests passed

### v0.1.1 (2026-04-17)
- 实现 Phase 1.4: 完整钱包核心 (Wallet, Session, Permission, AuditEntry)
- 实现 Phase 1.5: Persistence 模块结构 (Stub)
- 实现完整 CLI: wallet create/list/delete, session create/list, tx send, audit
- 添加权限解析器: view_balance, view_transactions, spend:max=, spend:daily=
- 实现审计日志: log_action, get_entries
- 修复 MoonBit 语法问题 (类型注解, mutability, pattern matching)

### v0.1.0 (2026-04-17)
- 初始化 MoonBit 项目结构
- 创建 GOAL.md 和 ROADMAP.md
- 实现基础的 CLI 框架和帮助输出
- 添加密码学和钱包的 stub 数据结构

---

## Phase 1.5: Architecture Refactoring (2026-04-18)

### 背景
原 `cmd/main/main.mbt` 为 869行的单文件，存在以下问题：
1. 代码组织混乱 - 所有功能挤在一个文件
2. 密码学实现使用LCG - 不安全
3. 交易仅为模拟 - 无法真正发送到测试网

### 架构拆分计划

#### 目标结构
```
moonkey/
├── moon.mod.json           # 模块配置
├── cmd/
│   ├── main/             # CLI入口 (保留)
│   │   ├── moon.pkg      
│   │   └── main.mbt      # 路由入口 (~100行)
│   ├── wallet/          # 钱包处理
│   │   ├── moon.pkg     
│   │   └── wallet.mbt    # handle_wallet
│   ├── session/          # Session处理
│   │   ├── moon.pkg     
│   │   └── session.mbt  # handle_session
│   ├── tx/              # 交易处理 (将改进)
│   │   ├── moon.pkg     
│   │   └── tx.mbt      # handle_tx + RPC
│   ├── crypto/          # 加密原语 (新增)
│   │   ├── moon.pkg     
│   │   ├── secp256k1.mbt # secp256k1实现 (纯MoonBit)
│   │   └── keccak.mbt  # Keccak256哈希
│   ├── rpc/            # JSON-RPC客户端 (新增)
│   │   ├── moon.pkg    
│   │   └── eth_rpc.mbt # Ethereum RPC
│   ├── agent/          # Agent协议
│   │   ├── moon.pkg    
│   │   └── agent.mbt  # handle_agent
│   ├── audit/          # 审计日志
│   │   ├── moon.pkg   
│   │   └── audit.mbt # handle_audit
│   └── utils/          # 通用工具
│       ├── moon.pkg   
│       ├── parse.mbt  # 参数解析
│       └── format.mbt # 格式化
└── storage/            # 现有存储模块
    ├── moon.pkg       #
    ├── storage.mbt   # 类型定义
    └── persist.mbt   # 持久化
```

#### 依赖关系
```
cmd/main (入口)
  ├── cmd/wallet  → storage
  ├── cmd/session → storage  
  ├── cmd/tx     → storage + cmd/crypto + cmd/rpc
  ├── cmd/crypto → (独立)
  ├── cmd/rpc    → moonbitlang/x/* (可选)
  ├── cmd/agent  → storage
  ├── cmd/audit → storage
  └── cmd/utils  → (独立)
```

#### 实施步骤

**Step 1: 创建子包骨架**
- 创建各子包的 moon.pkg 文件
- 验证包依赖正确

**Step 2: 移动代码**
- 从 main.mbt 移动 handle_* 函数到对应子包
- 保持接口不变

**Step 3: 实现 crypto 包**
- 实现 secp256k1 椭圆曲线运算
- 实现 ECDSA 签名
- 实现 Keccak256 哈希
- 实现 RIPEMD-160 (地址)

**Step 4: 实现 rpc 包**
- 实现 JSON-RPC 客户端
- 支持 eth_getBalance
- 支持 eth_getTransactionCount
- 支持 eth_sendRawTransaction

**Step 5: 更新 tx 包**
- 集成真实签名
- 集成 RPC 广播

### secp256k1 纯 MoonBit 实现规格

#### 需要实现的算法
| 算法 | 用途 | 状态 |
|------|------|------|
| secp256k1_curve_ops | 点加/倍点/乘法 | TODO |
| ecdsa_sign | 交易签名 | TODO |
| ecdsa_verify | 签名验证 | TODO |
| keccak256 | 交易哈希 | TODO |
| ripemd160 | 地址生成 | TODO |
| mod_inverse | 模逆元 | TODO |

#### 技术挑战
- MoonBit 整数范围受限 (无原生BigInt)
- 需要模拟大数运算
- 模逆元计算 (扩展欧几里得)

### JSON-RPC 接口规格

#### 支持的方法
```moonbit
pub enum RpcMethod {
  GetBalance(address: String, block: String?)
  GetTransactionCount(address: String, block: String?)
  SendRawTransaction(signed_tx: String)
  Call(to: String, data: String, block: String?)
}

pub enum RpcResponse {
  Success(result: String)
  Error(code: Int, message: String)
}
```

### 测试计划
1. 使用测试网地址验证 RPC 连接
2. 使用已知私钥测试签名
3. 使用小额交易测试广播

### 预估时间
- Step 1-2: 1-2小时
- Step 3: 4-8小时 (核心密码学)
- Step 4: 1-2小时  
- Step 5: 1小时

**状态: NOT STARTED**
