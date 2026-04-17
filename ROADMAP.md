# MOONKEY Roadmap

## Progress Summary (Last Updated: 2026-04-17)

### Phase 1: Foundation (Core Wallet) - In Progress

#### 1.1 Project Setup - DONE
- [x] 初始化 MoonBit 项目结构
- [x] 配置 moon.mod.json 和依赖
- [x] 设置构建流水线
- [ ] 编写基础 README 和文档 (TODO)

#### 1.2 密码学基础库 - Started
- [x] secp256k1 椭圆曲线实现 (stub)
- [x] ed25519 签名方案 (stub)
- [x] AES-256-GCM 对称加密 (stub)
- [x] Keccak256 / SHA-256 哈希 (stub)
- [ ] Argon2id 密钥派生 (TODO)

#### 1.3 密钥管理 - Started
- [x] KeyPair 生成
- [x] 私钥加密存储 (AES-256-GCM) - stub
- [ ] 密钥导入/导出 (TODO)
- [ ] 内存安全处理 (secure wipe) (TODO)

#### 1.4 钱包核心 - Started
- [x] Wallet 数据结构
- [x] 钱包创建命令 (help output)
- [ ] 钱包导入命令 (TODO)
- [ ] 钱包列表/查询 (TODO)
- [ ] 余额查询 (ETH) (TODO)

#### 1.5 本地存储 - Not Started
- [ ] SQLite 集成
- [ ] 钱包元数据持久化
- [ ] 加密的密钥存储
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
moonkey tx send --wallet <name> --to <address> --amount <amount>
moonkey tx sign --wallet <name> --tx <file>
moonkey tx broadcast --tx <file>
```

**Milestone**: Phase 2 完成时，用户可以发送 ETH 交易。

---

## Phase 3: Session Key System - Not Started

### 3.1 会话密钥设计
- [ ] SessionKey 数据结构
- [ ] 权限模型定义
- [ ] 密钥生成算法

### 3.2 权限引擎
- [ ] 权限解析器
- [ ] 权限验证器
- [ ] 权限组合逻辑

### 3.3 会话管理
- [ ] 会话创建/存储
- [ ] 会话过期处理
- [ ] 会话撤销
- [ ] 使用统计

### 3.4 Agent 协议
- [ ] 协议握手设计
- [ ] 会话认证流程
- [ ] 请求签名验证

### 3.5 CLI 命令
```bash
moonkey session create --wallet <name> [--expires <duration>] [--permissions <spec>]
moonkey session list --wallet <name>
moonkey session revoke --wallet <name> --session <id>
moonkey agent connect --wallet <name> --session <id>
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

## Phase 5: Audit System - Not Started

### 5.1 事件定义
- [ ] 事件类型枚举
- [ ] 事件数据结构
- [ ] 事件序列化

### 5.2 日志系统
- [ ] 事件记录器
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
moonkey audit log --wallet <name> [--type <event>]
moonkey audit export --wallet <name> --format json|csv
moonkey audit verify --wallet <name>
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
Phase 1 (Foundation) - IN PROGRESS ~15%
├── 1.1 Project Setup - DONE
├── 1.2 Cryptography (stubs) - PARTIAL
├── 1.3 Key Management - PARTIAL
├── 1.4 Wallet Core - PARTIAL
└── 1.5 Storage - NOT STARTED

Phase 2 (Transactions) - NOT STARTED
├── 2.1 Transaction Builder
├── 2.2 Signing & Broadcast
├── 2.3 Multi-chain
└── 2.4 CLI Commands

Phase 3 (Session Keys) - NOT STARTED
├── 3.1 Session Design
├── 3.2 Permission Engine
├── 3.3 Session Management
├── 3.4 Agent Protocol
└── 3.5 CLI Commands

Phase 4 (Policy Engine) - NOT STARTED
├── 4.1 Syntax Design
├── 4.2 Parser
├── 4.3 Evaluator
├── 4.4 Built-in Functions
└── 4.5 CLI Commands

Phase 5 (Audit) - NOT STARTED
├── 5.1 Event Definition
├── 5.2 Logger
├── 5.3 Exporter
└── 5.4 Verifier

Phase 6 (Polish) - NOT STARTED
├── 6.1 Interactive Mode
├── 6.2 Config Management
└── 6.3 Documentation
```

## File Creation Order

```
Week 1-2: Foundation
├── moon.mod.json - DONE
├── cmd/moonkey/main.mbt - DONE (minimal)
├── crypto/crypto.mbt - PARTIAL (stubs only)
├── wallet/wallet.mbt - PARTIAL (stubs only)
└── session/session.mbt - NOT CREATED YET

Week 3-4: Transactions
├── tx/builder.mbt - TODO
├── tx/signer.mbt - TODO
├── tx/ethereum.mbt - TODO
├── tx/rpc.mbt - TODO
└── CLI tx commands - TODO

Week 5-6: Session Keys
├── wallet/session.mbt - TODO
├── policy/permissions.mbt - TODO
├── agent/protocol.mbt - TODO
└── CLI session commands - TODO

Week 7-8: Policy Engine
├── policy/lexer.mbt - TODO
├── policy/parser.mbt - TODO
├── policy/evaluator.mbt - TODO
└── CLI policy commands - TODO

Week 9-10: Audit
├── audit/logger.mbt - TODO
├── audit/verifier.mbt - TODO
├── audit/exporter.mbt - TODO
└── CLI audit commands - TODO

Week 11-12: Polish
├── interactive mode - TODO
├── completion scripts - TODO
└── documentation - TODO
```

## Dependencies

### Phase 1 (Must have)
- `moonbitlang/core` - 标准库 (available)
- C FFI: secp256k1 library (libsecp256k1) - TODO
- C FFI: ed25519 library (libsodium) - TODO
- SQLite (via C FFI or pure MoonBit implementation) - TODO

### Phase 2+
- RPC client (HTTP/WebSocket) - TODO
- JSON parsing - TODO

### Phase 3+
- 权限表达式解析 - TODO

### Phase 4+
- 正则表达式引擎 - TODO

---

## Risks & Mitigations

| Risk | Impact | Mitigation |
|------|--------|------------|
| C FFI complexity | High | 使用成熟的 C 库，预编译二进制 |
| 密码学漏洞 | Critical | 外部审计，测试覆盖 |
| 性能问题 | Medium | 性能测试，profiling |
| 存储迁移 | Medium | 版本化 schema，迁移脚本 |
| MoonBit 语法学习曲线 | High | 参考官方文档和示例 |

## Success Criteria

Each phase is complete when:
1. 所有 CLI 命令可用
2. 单元测试覆盖率 > 80%
3. `moon check` 无错误
4. `moon test` 全部通过
5. 安全审查通过 (Phase 1, 3)

---

## Changelog

### v0.1.0 (2026-04-17)
- 初始化 MoonBit 项目结构
- 创建 GOAL.md 和 ROADMAP.md
- 实现基础的 CLI 框架和帮助输出
- 添加密码学和钱包的 stub 数据结构
