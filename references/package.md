# 以 notes 为例的 localWeb 包

以下是构建产物示意。源码中可用对象生成，避免多份清单被归档。

`dist/.codex-plugin/plugin.json`

```json
{
  "name": "willdeep-notes-demo",
  "version": "1.0.0",
  "interface": {"displayName":"便笺"},
  "description":"本地便笺"
}
```

`dist/.willdeep-plugin/plugin.json`

```json
{
  "schemaVersion": 1,
  "permissions": [],
  "contributes": {
    "destinations": [{"id":"notes","titleKey":"notes.title","mainPage":"notes.main","defaultPinned":true}],
    "pages": [{"id":"notes.main","runtime":"localWeb","entryPath":"ui/index.html"}],
    "commands": [{"id":"notes.open","titleKey":"notes.open","handler":{"type":"navigate","destination":"notes"}}],
    "menus": {"commandPalette":["notes.open"]}
  }
}
```

在 `dist/.willdeep-plugin/locales/zh-Hans.json` 写入 `{"notes.title":"便笺","notes.open":"打开便笺"}`，并在 en.json、ja.json 提供同键翻译。页面入口为 `dist/ui/index.html`，保留显式 head 供宿主注入。若使用自定义图标，放到 ui 下并在 destination 的 icon 指向包根相对路径。

## 宿主桥排错

| 现象 | 查什么 |
| --- | --- |
| 安装成功但入口不见 | 核对 ID、批准、启用、destination.mainPage 与 pages.id，查是否同名旧包覆盖 |
| 开发服务器正常，安装后空白 | 检查 iframe 控制台、相对路径、内联脚本转义和 CSP，避免依赖 CDN、动态 import 或根路径 |
| 复制报错 | 声明 clipboard.write 并从用户操作调用 window.willdeep.clipboard.write(text)，拒绝时让用户选择文本 |
| 点击下载没有反应 | Rust 宿主普通 iframe 不默认开放 allow-downloads，检查对应宿主版本，用可预览图片或可选择文本降级 |
| Worker 在宿主初始化失败 | 检查 worker-src 及其回退项 child-src。普通页面可能禁止 Worker。限制输入规模并提供无需子线程的处理路径 |
| 命令结果无法取字段 | executeCommand 返回 JSON 字符串，按约定解析；ai.providers 等返回结构化结果 |
| 主题或语言切换无效 | 监听 willdeep:context-changed，读取 getContext().locale，使用 --willdeep-bg、--willdeep-fg 和 color-scheme |
| 数据重开后丢失 | 异步 storage.get(key) 读取返回值的 value，写入用 storage.set(key, value)，只保存必要设置 |

Rust 宿主 0.206.0 的 GitHub 或 ZIP 安装器要求归档内只有一个插件根。压缩包不超过 64 MiB，最多 4096 项，单文件最多 32 MiB，总解压不超过 256 MiB。避免符号链接、绝对路径和上级跳转。其他版本以目标宿主实现为准。
