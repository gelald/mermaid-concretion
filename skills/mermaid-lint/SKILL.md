---
name: mermaid-lint
description: Use when checking or fixing mermaid diagram syntax errors, especially AI-generated mermaid code that fails to render. Triggers include "mermaid语法错误", "mermaid渲染失败", "修复mermaid", "check mermaid syntax", or when user provides .mmd/.mermaid files with rendering issues.
---

# Mermaid 语法检查与修复

检查 AI 生成的 mermaid 代码中的常见语法错误，支持 Flowchart 和 Sequence Diagram。

## 工作流程

```dot
digraph mermaid_lint {
    "读取 mermaid 代码" -> "识别图表类型";
    "识别图表类型" -> "按模式库逐项扫描";
    "按模式库逐项扫描" -> "有问题?";
    "有问题?" -> "输出错误报告\n(含行号和修复建议)" [label="是"];
    "有问题?" -> "输出: 语法正确" [label="否"];
    "输出错误报告\n(含行号和修复建议)" -> "用户确认修复?";
    "用户确认修复?" -> "输出完整修复代码" [label="是"];
    "用户确认修复?" -> "结束" [label="否"];
}
```

**两步式流程**：先报告错误清单，用户确认后再输出修复后的代码。

## 图表类型识别

| 声明关键词 | 图表类型 | 应用规则 |
|-----------|---------|---------|
| `graph` / `flowchart` | Flowchart | 规则 1-6 |
| `sequenceDiagram` | Sequence Diagram | 规则 7-10 |

## 错误模式库

### Flowchart 规则（1-6）

**规则 1：`:::` 类分配符前后有空格**

`:::` 必须紧贴节点定义的 `]` 和类名，中间不能有空格。

```
❌ Leone[里昂家族<br>黑手党] :::ally
✅ Leone[里昂家族<br>黑手党]:::ally

❌ Claude[主角] ::: protagonist
✅ Claude[主角]:::protagonist
```

**规则 2：节点 ID 含连字符**

节点 ID 只允许字母、数字、下划线。连字符会被解析为箭头语法的一部分。

```
❌ my-node[节点文本]
✅ my_node[节点文本]
```

**规则 3：含特殊字符的标签未加引号**

标签中含有 `:` `()` `[]` `{}` `&` 等特殊字符时，必须用双引号包裹。

```
❌ A[label: text]
✅ A["label: text"]

❌ B[函数(arg)]
✅ B["函数(arg)"]
```

注意：`<br>` 是 mermaid 支持的 HTML 标签，不需要引号包裹，但它和特殊字符同时出现时需要引号。

**规则 4：箭头语法中有多余空格**

箭头和边标签之间的空格会导致解析失败。

```
❌ A -->  |文本| B
✅ A -->|文本| B

❌ A ---  |文本| B
✅ A ---|文本| B
```

**规则 5：subgraph ID 含空格或特殊字符**

subgraph ID 不允许空格和特殊字符。用下划线作为 ID，方括号提供显示名称。

```
❌ subgraph my graph
✅ subgraph my_graph[my graph]

❌ subgraph graph-1
✅ subgraph graph_1
```

**规则 6：HTML 标签不闭合**

节点标签中的 HTML 标签应正确闭合。

```
❌ A[文本<br>更多内容]
✅ A[文本<br/>更多内容]
```

### Sequence Diagram 规则（7-10）

**规则 7：参与者名称含特殊字符**

参与者名称含空格、连字符等特殊字符时，需用引号包裹并设置别名。

```
❌ participant A-B
✅ participant "A-B" as A_B

❌ participant User Name
✅ participant "User Name" as User_Name
```

**规则 8：箭头类型语法错误**

消息箭头格式必须是 `发送方箭头类型接收方: 消息文本`。

```
❌ ->>text: msg
✅ A->>B: msg
```

**规则 9：Note 语法不完整**

Note 必须包含完整的位置、目标和文本。

```
❌ Note right of
✅ Note right of A: 说明文本

❌ Note over
✅ Note over A,B: 说明文本
```

**规则 10：结构块未闭合**

`loop` `alt` `opt` `critical` `break` `par` `rect` 等结构块必须以 `end` 关闭。

```
❌ loop 每秒检查
       A->>B: ping
   （缺少 end）

✅ loop 每秒检查
       A->>B: ping
   end
```

## 输出格式

### 第一步：错误报告

```
📋 发现 N 处语法问题：

  L9:  [规则1] `:::` 前有多余空格
       `Leone[里昂家族<br>黑手党] :::ally`
       修复 → `Leone[里昂家族<br>黑手党]:::ally`

  L35: [规则2] 节点ID含连字符
       `my-node[节点文本]`
       修复 → `my_node[节点文本]`

  ...

请确认是否修复以上问题？
```

### 第二步：修复输出

用户确认后，输出完整修复后的 mermaid 代码块。修复时：
- 按行号从上到下依次应用所有修复规则
- 保持原始缩进和格式风格
- 不修改无问题的代码行
