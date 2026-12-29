---
name: willdeep-plugin-dev
description: "开发、调试、打包和验收 WillDeep Desktop / Web 插件。适用于 localWeb 页面、双清单、宿主桥与权限、AI 供应商和 Magpie 模型选择、GitHub 插件中心安装排错。仅在用户要改插件或验证插件时使用。"
---

# WillDeep 插件开发

先判断用户要的是独立页面、带工具的插件，还是修复现有包。以下以 Rust 宿主的 localWeb 页面为例。已有插件保留原有 ID、技术栈及用户设置。宿主与插件分开版本管理，新增普通页面通常不需要改宿主。

## 1. 确认宿主契约

- 在目标环境看 `willdeep --version` 和 `willdeep plugin --help`。在相应版本的 [PLUGINS.md](https://github.com/niuwoai/willdeep-cli/blob/develop/docs/PLUGINS.md) 核对清单、权限与限制。有源码时优先读 `crates/willdeep-core/src/plugin/manifest.rs`、`crates/willdeep-cli/src/plugin_bridge.js`、`plugin_web.rs` 和 `web/src/PluginPage.tsx`。注意文档中 macOS 原生宿主与 Rust Desktop 的区别。
- 按实际动作列权限。纯计算不申请网络、文件系统或 AI。浏览器选择文件和用户主动粘贴可直接读取 File。写文本可申请 `clipboard.write`。涉及模型时再读 [AI 与 Magpie](references/ai.md)。
- 有 MCP、进程、网络或工具型命令时，先核对相应宿主的支持表、域名限制和审批流程，不把纯页面范例直接套到后端工具。

## 2. 做出可安装目录

按 [最小清单和页面约定](references/package.md) 连接两份清单、入口、菜单和语言包。建议新项目用 React + TypeScript、Yarn 和 esbuild。把版本、插件 ID 放在一个地方，构建时派生清单。给用户展示的文案走字典，跟随宿主语言、主题及窄窗口。

- 可以将 JS 打成 IIFE 并与 CSS 内联到 HTML。内联前转义脚本结束标签。独立资源使用入口相对路径。保留第三方许可。检查产物不含开发服务器、绝对路径、私密配置及外部依赖。
- 运行在不透明源 iframe，默认不能直接联网、读取父页或依靠浏览器存储。等待 `willdeep:context-changed`，同时读取首次 `getContext()`。能力存在仍可能被拒绝，显示可恢复错误，异步操作防止旧结果覆盖新输入。
- 设计空白、失败、取消与恢复路径。将解码内容、模型输出和文件名按文本渲染。有敏感输入时默认仅留在内存。

## 3. 用真实产物验收

先测纯逻辑与交互，再测构建后的 HTML。用 `sandbox="allow-scripts"` 的 iframe 和宿主 CSP 重放完整动作，至少覆盖嵌入页面、语言切换、权限拒绝和小窗口。模拟宿主只能证明插件侧行为。需要验证真实供应商时使用非敏感输入，记录回执，区分未测试和已通过。

将下列 SKILL_DIR 替换为本技能目录，运行包结构预检，再用隔离目录让 CLI 解析实际清单。

```sh
yarn install --frozen-lockfile
yarn test
yarn build
ruby "$SKILL_DIR/scripts/check_package.rb" ./dist
sandbox_home="$(mktemp -d)"
WILLDEEP_HOME="$sandbox_home" willdeep plugin install ./dist
WILLDEEP_HOME="$sandbox_home" willdeep plugin list
```

预检面向本文的 localWeb 包，不替代宿主的权限、归档和运行检查。测试第三方包先审查源码和构建脚本。只有用户要求本机安装时才写入真实插件目录。用 `willdeep plugin install ./dist`，按授权范围批准并启用，之后 `willdeep plugin info <id>` 核对版本与状态。内容、权限或来源变化可能需要重新批准。不要直接改注册表。

## 4. 按交付方式收尾

- GitHub 安装器不执行构建。用户要按仓库名安装时，默认分支归档应包含已构建的 dist 和唯一一份 .codex-plugin/plugin.json。避免源码模板产生第二份同名清单。仅发 ZIP 时可只打包 dist 的内容，保留点目录。
- 使用 `git archive` 或下载实际归档复查文件列表、版本和入口。更新版本、变更记录、安装说明、权限用途和数据去向。检查密钥、个人路径、缓存、测试报告和本地配置。只在授权范围内推送、公开或安装。
- 报告仓库、版本、安装入口、所测宿主与结果，列出实际限制。不要把 Git 推送当作本机启用或商店上架。

可参考 [快译](https://github.com/niuwoai/willdeep-plugin-translate) 的 AI 调用和 [方码](https://github.com/niuwoai/willdeep-plugin-qrcode) 的本地图像处理。
