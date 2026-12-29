# 宿主选模与真实回执

在 WillDeep Rust 宿主 0.206.0 上，读取列表需要 providers.read 或 ai.chat，调用需要 ai.chat。要使用本机 Magpie 的实时模型和路由组，额外申请 ai.magpie。权限变化后核对是否重新批准。不要把供应商配置文件、密钥、网关地址直接交给页面。

```ts
const { providers } = await window.willdeep.ai.providers()
const profile = providers.find(p => p.providerID === picked.provider)
if (!profile?.models.includes(picked.model)) throw new Error('unknownModel')
const streamID = crypto.randomUUID()
const receipt = await window.willdeep.ai.complete({
  provider: profile.providerID,
  model: picked.model,
  messages: [{role: 'user', content: text}],
  streamID,
  max_output_tokens: 1024
})
```

- 使用 providerID 和原始模型 ID 构造请求。显示名称仅作展示。预设用 flashModel 等宿主实际字段。不要过滤本地 provider，也不要硬编码本机列表。空模型档案可展示但不发送。刷新后选择失效要提示重选。
- Magpie 的 magpieCatalogLoaded 为 true 表示已加载，false 表示本次仅有预设，缺失表示宿主或权限未提供该能力。保留 group/ 前缀。宿主在调用扩展模型前会重新校验目录，处理 unknownModel 和 permissionDenied。
- 保存提交瞬间的选择与 streamID。停止操作使用 ai.cancel(streamID)，忽略过时回执。切换模型时保留旧译文的来源。回显 receipt.providerID、receipt.model 和 receipt.text，不用下拉框当前值替代真实回执。路由组名不证明最终上游型号。
- 单测至少覆盖空列表、切换模型、授权拒绝、路由组和慢响应。真实验收时同一段短文本依次切换两个可用模型，再测一个本地单模型档案。仅在用户授权后实际调用可能收费的服务。记录所选 ID 与回执，不输出密钥和私密文本。
