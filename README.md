# 拾知 · AI 知识卡片（高保真交互演示）

> **在线地址**
> - 演示页：https://kale41.github.io/ai-knowledge-card/
> - 分享页（发给组员用这个）：https://kale41.github.io/ai-knowledge-card/guide.html

一个**单文件**的移动端交互演示页面：语音录入 → AI 解析 → 生成知识卡片 → 用三个滑块实时调节卡片的**专业深度 / 趣味程度 / 内容长短** → 底部延伸阅读。

不需要构建、不需要依赖、不需要联网。双击 `index.html` 就能跑。

> 纯前端 Mock 演示：不调用真麦克风、不请求任何接口，所有文案都是预先写好的。
> 目的是把**交互与动效方案**先跑通，给产品 / 设计 / 前端对齐用。

## 两个入口

| 页面 | 给谁看 | 说明 |
| --- | --- | --- |
| `index.html` | 自己调、直接演示 | 就是那个手机界面本身 |
| `guide.html` | **发给组员 / 客户** | 左边一句话说明 + 三步上手，右边直接把真页面嵌进去，能点 |

分享给别人时发 `guide.html` 的链接就行，对方不用看代码、不用懂技术，点开就知道怎么玩。

---

## 预览

| 语音录入 | 正在聆听 | AI 解析 | 知识卡片 |
| :---: | :---: | :---: | :---: |
| ![待机](screenshots/01-idle.png) | ![聆听](screenshots/02-listening.png) | ![解析](screenshots/03-parsing.png) | ![卡片](screenshots/04-card.png) |

| 全部拉满（深入 / 有趣 / 详细） | 延伸阅读 / 知识溯源 |
| :---: | :---: |
| ![满档](screenshots/05-card-max.png) | ![资料](screenshots/06-sources.png) |

---

## 快速开始

### 本地直接看

```bash
# 方式一：直接双击 index.html

# 方式二：本地起个静态服务（手机连同一 WiFi 也能看）
npx serve .
# 或
python -m http.server 8080
```

> **Windows 上双击 index.html 没反应？**
> 多半是系统没有给 `.html` 关联默认程序。双击同目录的 `preview.cmd` 就行，
> 它会自己找 Edge / Chrome 打开，不用改系统设置。

### 在手机上看

1. 电脑跑 `npx serve .`，假设地址是 `http://192.168.1.5:3000`
2. 手机浏览器打开这个地址
3. 想全屏：iOS Safari「分享 → 添加到主屏幕」

---

## 动效与交互清单

| 环节 | 实现方式 | 代码位置 |
| --- | --- | --- |
| 麦克风按钮点击 | `:active` 缩放 + 三连错峰涟漪 | `§3.3 burstRipple()` |
| 声波涟漪 | 动态创建 `<span class="ripple">`，`@keyframes rippleOut` 扩散，`animationend` 自动回收 DOM | `@keyframes rippleOut` + `spawnRipple()` |
| 聆听中波形 | 26 根竖条，每根随机 `--peak / --dur / --delay`，用 `scaleY` 跳动（走 GPU，不触发重排） | `@keyframes waveBar` + `buildWave()` |
| 解析 Loading | 三层反向旋转弧 + 中心呼吸光核 + 绕行小点 + 进度条，纯 CSS 绘制 | `.neuron` 系列 |
| 卡片入场 | 5 段关键帧模拟弹簧：冲过头 → 回弹 → 落定 | `@keyframes cardSpringIn` |
| 语音转文字 | 逐字打印，标点处额外停顿；光标 `::after` 闪烁 | `typewriter()` |
| 卡片主体展开 | 高度 0 → 内容真实高度的过渡，再切回 `auto` | `expandCardBody()` |
| 滑块调参 | 外观每帧更新；**只有跨档才重写文案**；只动变化的那几块 | `paintSlider()` / `renderAll()` |
| 内容换档 | 单块 `slotIn` 淡入位移 + 卡片高度平滑过渡 | `setSlot()` / `withHeightTransition()` |
| 资料条目点击 | 缩到 97% + 从触点扩散水波 + Toast | `.source` / `.halo` |
| 无障碍 | 尊重 `prefers-reduced-motion` | 文件末尾媒体查询 |

---

## 三个维度是怎么组合的

三个滑块各分三档（低 / 中 / 高），如果穷举就是 27 种组合，维护起来会死。

这里拆成了**内容块**：

```
专业深度  →  定义文案（3 条）
趣味程度  →  比喻块（不显示 / 短 / 长）
内容长短  →  要点条数（2 / 3 / 4 条）+ 补充说明（显示 / 不显示）
专业深度  →  公式（仅"深入"档出现）
```

于是只需要维护 `3 + 3 + 4 + 1 + 1` 条文案，而渲染时**只有真正变化的那一块会播动画**，切起来干净。

---

## 二次开发

### 换主题色

只需要改 `:root` 里的变量，全站跟着变：

```css
:root {
  --sage:      #7E9384;   /* 主色 */
  --sage-deep: #5C7264;   /* 主色深 */
  --sage-mist: #E4EAE1;   /* 主色极浅 */
  --cream:     #F7F5EF;   /* 背景 */
}
```

已经预留好的三套色（改注释里那行即可）：

- 莫兰迪灰绿 + 奶油底（当前）
- 想要冷一点：`--sage: #8A8FA8; --sage-deep: #6B7089; --cream: #F6F6F8;`
- 想要暖一点：`--sage: #C2A182; --sage-deep: #9C7E60; --cream: #FAF5EE;`

### 换知识点

只改 `CONTENT` 和 `TRANSCRIPT` 两个对象，UI 一行都不用动：

```js
const TRANSCRIPT = '你的语音转写原文……';

const CONTENT = {
  defs:     ['浅显版', '适中版', '深入版'],
  analogies:[null, '短比喻', '长比喻'],
  formula:  '仅深入档显示',
  points:   ['要点1', '要点2', '要点3', '要点4'],  // 2/3/4 条按长短档取前 N 条
  note:     '仅详细档显示'
};
```

### 接真实语音

替换 `startListening()` 里的模拟逻辑即可：

```js
async function startListening() {
  const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
  // MediaRecorder 录制 → 停止后 POST 到 ASR 接口
  // 拿到文字后替换 TRANSCRIPT，再走现有的解析动画
}
```

注意：`getUserMedia` 需要 HTTPS 或 `localhost`，`file://` 下会被浏览器拒绝。

### 接真实 AI 改写

把 `renderAll()` 里读本地 `CONTENT` 的部分换成请求即可，建议保留"先本地切、再异步替换"的策略，避免拖动滑块时卡顿。

---

## 目录结构

```
.
├── index.html                      # 演示页，全部内容都在这一个文件里
├── guide.html                      # 分享页：说明 + 内嵌演示，发给组员用这个
├── screenshots/                    # README 用的状态截图
├── .github/workflows/pages.yml     # 推上去自动部署 GitHub Pages
├── preview.cmd                     # Windows 双击打开演示（没关联 .html 时用）
├── push-to-github.ps1              # 一键建远程并推送（Windows）
├── LICENSE
└── README.md
```

`index.html` 内部按模块分节，注释里都有编号，方便团队分享时按顺序讲：

```
§1  内容数据（Mock）
§2  工具函数
§3  录音 / 声波涟漪 / 波形
§4  解析等待
§5  卡片入场 + 逐字打印
§6  滑块 → 文本重写（核心差异化功能）
§7  资料索引点击反馈
§8  重置
§9  演示辅助
```

---

## 发布到 GitHub Pages

> **前置条件：仓库必须是 Public。**
> 免费账号的**私有**仓库不支持 Pages，开了也是 404。
> 改法：仓库 Settings → General → 拉到最底 Danger Zone → Change repository visibility → Make public。

推送后，在仓库 **Settings → Pages → Source** 选择 **GitHub Actions**，等 workflow 跑完就能拿到地址：

```
https://<你的用户名>.github.io/ai-knowledge-card/          ← 直接进演示
https://<你的用户名>.github.io/ai-knowledge-card/guide.html ← 发人的分享页
```

仓库里已经带好了 `.github/workflows/pages.yml`，不用额外配置。

---

## 兼容性

- Chrome / Edge 120+、Safari 16+、Firefox 120+
- 滑块做了 `-webkit-` 与 `-moz-` 两套样式
- 桌面端显示为手机外框；宽度 ≤ 520px 时自动铺满全屏

---

## 已知边界

- 全部为 Mock 数据，没有真实 ASR / LLM 调用
- 延伸阅读的条目点击只弹 Toast，不跳转（避免演示时跳出页面）
- 逐字打印按字符切分，中英混排时英文单词会被逐字母打出来（真要上线建议换成按词切分）

---

## License

MIT
