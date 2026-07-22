---
kind: external_dependency
name: Qoder IDE 与 Agent 平台
slug: qoder
category: external_dependency
category_hints:
    - vendor_identity
scope:
    - '**'
---

### Qoder 平台
- **角色**：项目使用的 AI 驱动开发 IDE 及 Agent 编排平台，提供 L1（AI 规则层）能力
- **集成点**：`.qoder/` 目录下的 agents、commands、rules、skills 等配置
- **核心能力**：通过 AGENTS.md 声明架构约束、通过 skills/agents 实现模板化代码生成、通过 repowiki 自动构建项目知识库
- **使用模式**：脚手架模板依赖 Qoder 的 Agent 生态进行全栈 CRUD 自动生成、需求文档生成、测试用例生成等自动化工作流
- **验证方式**：参考官方文档 https://qoder.jibao168.com/ 和 Agent 文档 https://agent.jibao168.com/