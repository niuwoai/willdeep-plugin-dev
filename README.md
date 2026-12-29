# WillDeep 插件开发 Skill

给 Codex 使用的 [WillDeep 插件开发流程](SKILL.md)。从一个 localWeb 页面开始，生成可以在插件中心按 GitHub 仓库名安装的包。含本地检查脚本、[双清单示例](references/package.md)和 [AI 与 Magpie 接入说明](references/ai.md)。

## 安装

确认目标目录未被其他技能占用后，执行以下命令，再开启新的 Codex 会话。

```sh
git clone https://github.com/niuwoai/willdeep-plugin-dev.git "${CODEX_HOME:-$HOME/.codex}/skills/willdeep-plugin-dev"
```

可以直接用这样的请求开始。

> 用 $willdeep-plugin-dev 开发一个离线文本统计插件，支持中英日文界面。请验证打包和隔离安装。

## 单独检查插件

在插件仓库根目录执行下列命令。需要 Ruby 3.1 或更高版本，无额外 gem。

```sh
ruby "${CODEX_HOME:-$HOME/.codex}/skills/willdeep-plugin-dev/scripts/check_package.rb" ./dist
```

返回 JSON，错误时退出码为 1。脚本面向带导航入口的 localWeb 插件，检查包结构和引用关系。运行时审批、宿主版本兼容和实际页面行为需另行验证。

参考实现包括 [快译](https://github.com/niuwoai/willdeep-plugin-translate) 和 [方码](https://github.com/niuwoai/willdeep-plugin-qrcode)。
