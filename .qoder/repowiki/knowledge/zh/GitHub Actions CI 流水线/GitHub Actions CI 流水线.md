---
kind: external_dependency
name: GitHub Actions CI 流水线
slug: github-actions
category: external_dependency
category_hints:
    - vendor_identity
scope:
    - '**'
---

### GitHub Actions 持续集成
- **角色**：L2 机器强制质量门的核心载体，在每次推送时自动执行质量检查
- **集成点**：`.github/workflows/ci.yml` 配置文件
- **核心流程**：后端执行 `mvn -B clean verify`（触发 ArchUnit/Checkstyle/JaCoCo），前端执行 `tsc --noEmit` 和 `build`
- **质量门禁**：任何阶段失败都会阻止代码合并，确保代码质量和架构规范
- **与 Maven 集成**：通过 maven-checkstyle-plugin 和 jacoco-maven-plugin 在 verify 阶段自动执行