# mermaid-lint Skill Design

## 目标

创建一个 Claude Code skill，用于检查和修复 AI 生成的 mermaid 代码中的常见语法错误。覆盖 Flowchart 和 Sequence Diagram 两种最常用的图表类型。

## 工作流程

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│  1. 扫描     │───▶│  2. 报告     │───▶│  3. 修复     │
│  按模式库逐项 │    │  列出所有错误  │    │  确认后输出   │
│  检查语法     │    │  含行号和说明  │    │  完整修复代码  │
└─────────────┘    └─────────────┘    └─────────────┘
```

两步式：先报告错误清单，用户确认后再输出修复后的代码。

## 错误模式库

### Flowchart（graph / flowchart）

| # | 错误模式 | 错误示例 | 修复规则 |
|---|---------|---------|---------|
| 1 | `:::` 类分配符前后有空格 | `] :::ally` | `]:::ally` |
| 2 | 节点 ID 含连字符 | `my-node[文本]` | `my_node[文本]` |
| 3 | 含特殊字符的标签未加引号 | `A[label: text]` | `A["label: text"]` |
| 4 | 箭头语法中有多余空格 | `-->  \|text\|` | `-->\|text\|` |
| 5 | subgraph ID 含空格/特殊字符 | `subgraph my graph` | `subgraph my_graph[my graph]` |
| 6 | HTML 标签不闭合 | `[文本<br>更多]` | `[文本<br/>更多]`（视情况） |

### Sequence Diagram（sequenceDiagram）

| # | 错误模式 | 错误示例 | 修复规则 |
|---|---------|---------|---------|
| 7 | 参与者名称含特殊字符 | `participant A-B` | `participant "A-B" as A_B` |
| 8 | 箭头类型与语法混用 | `->>text: msg` | `A->>B: msg` |
| 9 | Note 语法不完整 | `Note right of` | `Note right of A: text` |
| 10 | loop/alt/opt 块未闭合 | `loop` 无 `end` | 添加 `end` |

## 技术方案

- **方案 A（已选定）**：基于错误模式库的静态检查，零外部依赖
- 放弃方案 B（模式库 + mermaid CLI）因需要安装外部依赖

## 输出格式

**第一步 - 报告**：

```
📋 发现 N 处语法问题：
  L9:  `:::` 前有多余空格 → `]:::ally`
  L35: 节点ID含连字符 → 改用下划线
```

**第二步 - 修复**（用户确认后）：输出完整修复后的 mermaid 代码。

## Skill 触发条件

- 用户提供 mermaid 代码要求检查/修复
- 用户说"检查 mermaid 语法"、"修复 mermaid"等
- 文件扩展名为 `.mmd` 或 `.mermaid`
