# MOONKEY Roadmap

## Progress Summary (Last Updated: 2026-04-17)

### Overall Progress: ~48%

---

## Phase 1: Foundation (Core Wallet) - ~70% Complete

#### 1.1 Project Setup - ✅ DONE
- [x] 初始化 MoonBit 项目结构
- [x] 配置 moon.mod.json 和依赖
- [x] 设置构建流水线
- [x] 编写基础 README 和文档

#### 1.2 密码学基础库 - ✅ Stub (占位实现)
- [x] secp256k1 椭圆曲线实现 (stub)
- [x] ed25519 签名方案 (stub)
- [x] AES-256-GCM 对称加密 (stub)
- [x] Keccak256 / SHA-256 哈希 (stub)
- [ ] Argon2id 密钥派生 (TODO)

#### 1.3 密钥管理 - ⚠️ Partial
- [x] KeyPair 生成
- [x] 私钥加密存储 (AES-256-GCM) - stub
- [ ] 密钥导入/导出 (TODO)
- [ ] 内存安全处理 (secure wipe) (TODO)

#### 1.4 钱包核心 - ✅ DONE
- [x] Wallet 数据结构
- [x] 钱包创建命令 (`wallet create`)
- [x] 钱包列表命令 (`wallet list`)
- [x] 钱包删除命令 (`wallet delete`)
- [x] 钱包导入命令 (`wallet import`)
- [ ] 余额查询 (ETH) (TODO)

#### 1.5 本地存储 - ✅ DONE
- [x] Persistence 模块结构
- [x] Wallet/Session/AuditLog 数据结构
- [x] 权限解析器 (Permission parser)
- [x] 完整文件 I/O 持久化 (JSON files)
- [ ] 数据迁移机制 (TODO)

**Milestone**: Phase 1 ~70% 完成，用户可以创建钱包、查看列表、删除钱包。

---

## Phase 2: Transaction Engine - ❌ Not Started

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
moonkey tx send --wallet <name> --to <address> --amount <amount>  # ✅ DONE (simulation)
moonkey tx sign --wallet <name> --tx <file>                       # ❌ TODO
moonkey tx broadcast --tx <file>                                    # ❌ TODO
```

**Milestone**: Phase 2 完成时，用户可以发送 ETH 交易。

---

## Phase 3: Session Key System - ~60% Complete

### 3.1 会话密钥设计 - ✅ DONE
- [x] SessionKey 数据结构 (Session)
- [x] 权限模型定义 (Permission enum)
- [ ] 密钥生成算法 (TODO)

### 3.2 权限引擎 - ⚠️ Partial
- [x] 权限解析器 (Permission::parse)
- [x] 权限验证器 (PermissionValidator)
- [ ] 权限组合逻辑 (TODO)

### 3.3 会话管理 - ✅ DONE
- [x] 会话创建 (`session create`)
- [x] 会话列表 (`session list`)
- [x] 会话撤销 (`session revoke`)
- [x] 会话过期处理 (`session cleanup`)
- [x] 会话 expiration (`--expires` flag)
- [ ] 使用统计 (TODO)

### 3.4 Agent 协议 - ✅ DONE
- [x] AgentRequest/AgentResponse 数据结构
- [x] AgentContext 会话认证
- [x] 权限检查 (check_permission)
- [x] 操作执行 (execute: balance, transactions, send)
- [ ] 请求签名验证 (TODO - stub)

### 3.5 CLI 命令
```bash
moonkey session create --wallet <name> [--expires <duration>] [--permissions <spec>]  # ✅ DONE
moonkey session list --wallet <name> [--all]                                         # ✅ DONE
moonkey session revoke --wallet <name> --session <id>                                 # ✅ DONE
moonkey session cleanup                                                               # ✅ DONE
moonkey agent connect --session <id>                                                  # ✅ DONE
moonkey agent call --session <id> --method <op> [--param <key=value>]                  # ✅ DONE
```

**Milestone**: Phase 3 完成时，第三方 agent 可以通过受限的 Session Key 操作钱包。

---

## Phase 4: Policy Engine - ❌ Not Started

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
moonkey policy create --name <name> --file <policy.txt>    # ❌ TODO
moonkey policy validate --file <policy.txt>                # ❌ TODO
moonkey policy attach --wallet <name> --policy <name>     # ❌ TODO
moonkey policy list                                       # ❌ TODO
```

**Milestone**: Phase 4 完成时，用户可以使用自然语言策略控制交易行为。

---

## Phase 5: Audit System - ~40% Complete

### 5.1 事件定义 - ✅ DONE
- [x] 事件类型枚举 (AuditEntry)
- [x] 事件数据结构 (timestamp, action, wallet, details)
- [x] 事件序列化

### 5.2 日志系统 - ✅ DONE
- [x] 事件记录器 (AuditLog::log_action)
- [x] 日志清理 (AuditLog::remove_invalid_entries, compact)
- [x] 审计日志 cleanup CLI (`audit cleanup`)

### 5.3 导出工具 - ❌ Not Started
- [ ] JSON 导出
- [ ] CSV 导出
- [ ] 过滤和查询
- [ ] 报告生成

### 5.4 验证器 - ❌ Not Started
- [ ] Chain Hash (Merkle-like)
- [ ] 完整性验证
- [ ] 日志压缩

### 5.5 CLI 命令
```bash
moonkey audit                      # ✅ DONE (显示日志)
moonkey audit log --wallet <name> [--type <event>]  # ❌ TODO
moonkey audit export --wallet <name> --format json|csv  # ❌ TODO
moonkey audit verify --wallet <name>  # ❌ TODO
```

**Milestone**: Phase 5 完成时，所有操作都有完整的不可篡改审计轨迹。

---

## Phase 6: UX & Polish - ❌ Not Started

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

## Phase 7: Advanced Features - ❌ Not Started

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

## Implementation Order (进度概览)

```
Phase 1 (Foundation) - ~70% ✅
├── 1.1 Project Setup - ✅ DONE
├── 1.2 Cryptography (stubs) - ✅ DONE
├── 1.3 Key Management - ⚠️ PARTIAL
├── 1.4 Wallet Core - ✅ DONE
└── 1.5 Storage - ✅ DONE

Phase 2 (Transactions) - ❌ NOT STARTED
├── 2.1 Transaction Builder
├── 2.2 Signing & Broadcast
├── 2.3 Multi-chain
└── 2.4 CLI Commands

Phase 3 (Session Keys) - ~80% ⚠️
├── 3.1 Session Design - ✅ DONE
├── 3.2 Permission Engine - ⚠️ PARTIAL (PermissionValidator ✅)
├── 3.3 Session Management - ✅ DONE
├── 3.4 Agent Protocol - ✅ DONE
└── 3.5 CLI Commands - ✅ MOSTLY DONE

Phase 4 (Policy Engine) - ❌ NOT STARTED
├── 4.1 Syntax Design
├── 4.2 Parser
├── 4.3 Evaluator
├── 4.4 Built-in Functions
└── 4.5 CLI Commands

Phase 5 (Audit) - ~40% ⚠️
├── 5.1 Event Definition - ✅ DONE
├── 5.2 Logger - ✅ DONE
├── 5.3 Exporter - ❌ NOT STARTED
└── 5.4 Verifier - ❌ NOT STARTED

Phase 6 (Polish) - ❌ NOT STARTED
Phase 7 (Advanced) - ❌ NOT STARTED
```

---

## Known Issues (已知问题)

### ✅ Fixed Issues (已修复问题)

1. **Wallet Deletion Bug** - ✅ 已修复 (v0.1.11)
   - 钱包删除时只从内存移除，文件未删除
   - **修复**: 添加 `Persistence::remove_wallet()` 方法
   - CLI `wallet delete` 现在正确删除磁盘文件

2. **Duplicate substring() Function** - ✅ 已修复 (v0.1.11)
   - main.mbt 和 persist.mbt 各有一份 substring 实现
   - **修复**: 将 persist.mbt 的版本设为 public，统一使用

3. **MoonBit WASM String Indexing** - ✅ 已修复
   - `s[i]` 在 WASM 模式下返回 `UInt16` (code point)，不是 `Char`
   - **修复**: 使用 `s[i].to_int()` 获取代码点，然后用 `Int::unsafe_to_char(code).to_string()` 构建字符串

4. **Permission Slice Off-by-one** - ✅ 已修复
   - `s[10:]` for "spend:max=" and `s[12:]` for "spend:daily="

5. **Session Permissions Parsing** - ✅ 已修复

6. **Audit Log Empty Entries** - ✅ 已修复
   - `AuditLog::remove_invalid_entries()` - 移除 timestamp=0 或空 action 的条目
   - `AuditLog::compact()` - 移除重复条目
   - CLI: `moonkey audit cleanup` 命令

7. **Int Overflow in string_to_int** - ✅ 已修复 (v0.1.9)
   - 返回类型从 Int 改为 Int64，处理大于 2^31 的数字
   - 使用 `reinterpret_as_uint64()` 替代废弃的 `to_uint64()`

8. **Session ID Out-of-bounds** - ✅ 已修复 (v0.1.9)
   - LCG 可能生成超出字符表范围的索引
   - 添加模运算确保索引在有效范围内

### ❌ Missing Features (缺失功能)

1. **Real wallet import/export** - 需要实现私钥导入/导出
2. **Transaction signing** - 需要真实的 secp256k1 签名
3. **RPC client** - 需要 Ethereum RPC 客户端
4. **Policy engine** - 策略引擎解析器和评估器
5. **Audit chain hash** - 审计日志链式哈希验证

### ⚠️ Security Notes (安全注意事项)

1. **Address Generation** - ⚠️ IMPROVED (但仍然是 stub)
   - 当前使用 LCG (线性同余生成器) + entropy mixing
   - 仅用于演示，**不适用于生产环境**
   - 需要 secp256k1 C FFI 实现真正的密钥派生

2. **Session ID Generation** - ⚠️ IMPROVED (但仍然是 stub)
   - 当前使用 LCG + entropy mixing
   - 仅用于演示，**不适用于生产环境**
   - 需要 HMAC-based token 生成

3. **No Private Key Encryption** - AES-256-GCM 加密是 stub，需要 C FFI 实现
4. **No Secure Memory Wipe** - 私钥在内存中不会自动清除

---

## Dependencies (依赖)

### Phase 1 ✅
- `moonbitlang/core` - 标准库 (已可用)
- `moonbitlang/x/fs` - 文件 I/O (已使用)
- C FFI: secp256k1 library - ❌ TODO (stub)
- C FFI: ed25519 library - ❌ TODO (stub)

### Phase 2+ ❌
- RPC client (HTTP/WebSocket) - TODO
- JSON parsing - ✅ 自定义解析器 (persist.mbt)

### Phase 3+ ⚠️
- Permission::parse - ✅ DONE
- PermissionValidator - ✅ DONE

### Phase 4+ ❌
- 正则表达式引擎 - TODO

---

## File Structure (文件结构)

```
moonkey/
├── moon.mod.json              # Module config
├── moon.pkg                   # Root package (empty)
├── moonkey.mbt               # Library stub
├── ROADMAP.md                # This file
├── cmd/main/
│   ├── moon.pkg             # Main package config
│   └── main.mbt             # CLI entry point
└── storage/
    ├── moon.pkg             # Storage package config
    ├── storage.mbt          # Types: Wallet, Session, Permission, PermissionValidator, AuditLog
    └── persist.mbt          # Persistence layer (JSON file I/O)
```

---

## Changelog (变更日志)

### v0.1.13 (2026-04-18) - Feature Additions
- **NEW**: Wallet import command
  - `moonkey wallet import --name <name> --address <address> [--chain <chain>]`
  - Validates Ethereum address format (0x prefix + 40 hex chars)
  - Records action in audit log
- **NEW**: Session stats command
  - `moonkey session stats [--wallet <name>]`
  - Shows session counts by wallet
- **NEW**: Audit log filtering
  - `moonkey audit [--wallet <name>] [--type <prefix>]`
  - Filter by wallet name and action type prefix
- **Tests**: 69/69 passing

### v0.1.12 (2026-04-17) - Test Coverage Improvement
- **NEW**: Added 17 comprehensive unit tests
  - persist.mbt: sanename, find_literal, unquote, split_by_colon, uint64_to_string, string_to_int edge cases
  - storage.mbt: Permission parse errors, PermissionValidator edge cases, Session boundary tests, AgentResponse error codes
- **Tests**: 69/69 passing
- **Coverage**: storage.mbt ~95%, persist.mbt ~80%

### v0.1.11 (2026-04-17) - Bug Fixes & Refactoring
- **FIXED**: Wallet deletion now properly removes file from disk
  - Added `Persistence::remove_wallet()` method
  - Updated `wallet delete` command to call remove_wallet
- **REFACTORED**: Deduplicated substring function
  - Made persist.mbt's substring() public
  - Removed duplicate from main.mbt
  - Now uses centralized helper from storage package
- **Tests**: 52/52 passing

### v0.1.10 (2026-04-17) - Test Coverage Improvement
- **NEW**: Added 8 more comprehensive unit tests
  - AgentContext edge cases (invalid amount, missing parameters)
  - AgentResponse::is_success tests
  - AuditLog get_entries and log_action tests
  - persist.mbt helper tests (ends_with, find_char)
- **Tests**: 47/47 passing

### v0.1.9 (2026-04-17) - Critical Bug Fixes
- **FIXED**: Int overflow in string_to_int for large numbers
  - Changed return type from Int to Int64 to handle numbers > 2^31
  - Fixed UInt64 parsing for expires_at timestamps
  - Fixed deprecated to_uint64() warning (use reinterpret_as_uint64)
- **FIXED**: Session ID generation out-of-bounds access
  - Added modulo operation to ensure index is within character string bounds
- **NEW**: Added extract_optnum test for large number parsing

### v0.1.8 (2026-04-17) - Test Coverage Improvement
- **NEW**: Added 18 comprehensive unit tests
  - WalletStore operations tests
  - SessionStore operations tests
  - Permission parsing edge cases
  - AgentContext execute tests
  - persist.mbt helper function tests (trim, substring, json_escape, etc.)
- **FIXED**: Permission::parse off-by-one error for "spend:daily=" prefix
- **FIXED**: parse_amount function for WASM compatibility (code point handling)
- **FIXED**: extract_optstr pattern matching bug
- **NOTE**: Test coverage improved from ~28% to ~45%

### v0.1.7 (2026-04-17) - Security Improvements
- **IMPROVED**: Address and session ID generation
  - Added LCG (Linear Congruential Generator) for better randomness
  - Added entropy mixing function for improved unpredictability
  - Added security warnings in code comments
- **NOTE**: These are still stubs, not suitable for production use
- **REQUIRED**: Real implementation needs secp256k1 C FFI

### v0.1.6 (2026-04-17) - Audit Log Cleanup
- **FIXED**: Audit Log empty entries issue
  - `AuditLog::remove_invalid_entries()` - removes entries with timestamp=0 or empty action
  - `AuditLog::compact()` - removes duplicate entries
  - `moonkey audit cleanup` CLI command
- **NEW**: 3 unit tests for audit log cleanup
- **UPDATED**: Made AuditLog.entries field mutable for cleanup operations

### v0.1.5 (2026-04-17) - Agent Protocol
- **NEW**: Agent Protocol for AI agent integration
  - `AgentRequest` struct with session_id, op, params, timestamp
  - `AgentResponse` enum: Success, Error, Forbidden, Unauthorized
  - `AgentContext` with authentication and permission checking
  - Operations: `balance`, `transactions`, `send`
- **NEW**: CLI commands for agent interaction
  - `agent connect --session <id>` - Connect to a session
  - `agent call --session <id> --method <op> --param <key=value>` - Execute operation
- **NEW**: 6 unit tests for AgentContext

### v0.1.4 (2026-04-17) - Session Expiration
- **NEW**: Session expiration handling
  - `Session::is_expired(now)` - check if session is expired
  - `Session::time_remaining(now)` - get time remaining until expiration
  - `SessionStore::remove_expired_sessions(now)` - clean up expired sessions
  - `SessionStore::list_active_sessions(now)` - filter active sessions
- **NEW**: `session create --expires <duration>` - set session expiration
  - Duration formats: `1h`, `30m`, `7d`, `2w` (hours, minutes, days, weeks)
- **NEW**: `session list --all` - show all sessions including expired
- **NEW**: `session cleanup` - remove expired sessions from storage
- **NEW**: 4 unit tests for session expiration
- **UPDATED**: Session list now shows expiration status

### v0.1.3 (2026-04-17) - Recent Fixes
- **FIXED**: MoonBit WASM string indexing quirk (code points vs chars)
- **FIXED**: Permission slice off-by-one error in Permission::parse
- **FIXED**: Session permissions parsing in persist.mbt
- **NEW**: Session revoke command (`session revoke --wallet <name> --session <id>`)
- **NEW**: PermissionValidator implemented
  - `can_view_balance()`, `can_view_transactions()`, `can_spend()`
  - `can_perform()` for generic action validation
  - `get_spend_limit()` to get max spend limit
- **NEW**: 4 unit tests for PermissionValidator
- **UPDATED**: ROADMAP.md with accurate progress

### v0.1.2 (2026-04-17) - Persistence Fix
- **FIXED**: Persistence layer - JSON file I/O now working correctly
- Persistence uses `@moonbitlang/x/fs` with proper try-catch error handling
- Wallet, Session, and AuditLog persistence verified working

### v0.1.1 (2026-04-17) - Core Features
- 实现 Phase 1.4: 完整钱包核心 (Wallet, Session, Permission, AuditEntry)
- 实现 Phase 1.5: Persistence 模块结构
- 实现完整 CLI: wallet create/list/delete, session create/list, tx send, audit
- 添加权限解析器: view_balance, view_transactions, spend:max=, spend:daily=
- 实现审计日志: log_action, get_entries
- 修复 MoonBit 语法问题 (类型注解, mutability, pattern matching)

### v0.1.0 (2026-04-17) - Initial Setup
- 初始化 MoonBit 项目结构
- 创建 ROADMAP.md
- 实现基础的 CLI 框架和帮助输出
- 添加密码学和钱包的 stub 数据结构

---

## Success Criteria (成功标准)

Each phase is complete when:
1. ✅ 所有 CLI 命令可用
2. ⚠️ 单元测试覆盖率 > 80% (当前 ~70% for storage模块)
3. ✅ `moon check` 无错误
4. ✅ `moon test` 全部通过 (当前 69/69)
5. ❌ 安全审查通过 (Phase 1, 3) - 未进行
