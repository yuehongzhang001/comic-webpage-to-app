# 漫画源解析：已知局限与优化方向

本文档记录 `ComicSource` 解析体系（`MangaDexSource` + `ConchSource`）当前的能力边界，以及后续要补的优化项。背景见 [`conch_source.dart`](../lib/sources/conch_source/conch_source.dart)、[`image_caching.md`](image_caching.md)。

## 现状回顾

```mermaid
flowchart TD
    U["用户输入漫画 URL"] --> R["ComicSourceRegistry.findSource"]
    R -->|"host 命中"| MD["MangaDexSource<br/>官方 JSON API"]
    R -->|"兜底：任意 http(s)"| CS["ConchSource"]
    CS --> T1{"已知模板选择器<br/>命中？"}
    T1 -- "是" --> P1["精确解析<br/>(.hl-dc-title / #hl-plays-list / .img-wrap)"]
    T1 -- "否" --> T2["结构启发式<br/>(找链接/图片最多的列表容器)"]
    T2 --> P2["尽力而为的解析结果"]
```

`ConchSource` 是唯一处理"纯 HTML 抓取"类站点的适配器：先试写死的模板选择器，落空再退到启发式（详见 [`conch_constants.dart`](../lib/sources/conch_source/conch_constants.dart) 里的选择器和启发式阈值）。这套两层策略能覆盖**服务端渲染**的站点，但对**客户端渲染**的站点完全无能为力——这是目前最大的已知缺口，下面详细说。

## 缺口 1：JS 客户端渲染的站点解析不出真实内容（已在生产中复现）

**复现记录**：`rouman5.com`（Next.js 站点）打开章节后图片全黑。日志显示服务端直接吐出的 HTML 里，章节页的 174 个 `<img>` 全是占位符：

```html
<img id="image_0" src="/loading.jpg" class="z-index: 1">
```

真实图片 URL 是浏览器执行 JS 后才异步填进 DOM 的。`ConchSource` 只发 `Dio` HTTP 请求拿静态 HTML，不执行任何 JS，所以启发式再怎么调也拿不到真实数据——**这不是选择器/启发式精度问题，是这类站点根本没有可抓取的服务端内容**。

### 可选方案

| 方案 | 说明 | 优点 | 缺点 |
|---|---|---|---|
| **反查该站点的数据接口** | 大多数 Next.js/Nuxt 等 SSR 框架，客户端 JS 最终也是通过一个 JSON 接口（或页面自带的 `__NEXT_DATA__` / `self.__next_f.push(...)` 流式脚本）拿到图片列表；抓包找到这个接口后直接请求它 | 快、稳定、不引入新依赖 | 每个站点/框架要单独适配，接口一变就失效；这次没有抓包，具体接口未知 |
| **WebView 动态渲染兜底** | 项目已在 `pubspec.yaml` 声明 `webview_flutter` 依赖，但 `lib/` 里从未真正使用；`DynamicPageTimeoutException`（见 [`app_exception.dart`](../lib/core/errors/app_exception.dart)）也已预留但未接入任何调用点。做法是：已知选择器和 HTML 启发式都失败时，用无头 WebView 实际加载页面、等待 JS 执行完、再读渲染后的 DOM | 通用，理论上能覆盖任意 JS 渲染的站点，不用逐站适配 | 明显更重更慢（要拉起真实浏览器内核）、需要处理超时/白屏检测、内存占用上升，对批量刷新章节目录的场景不友好 |
| **优先探测框架内嵌的初始数据脚本** | 在启发式 HTML 扫描之前先加一层：检测页面里是否有 `<script id="__NEXT_DATA__" type="application/json">` 或类似的初始状态脚本，直接解析里面的 JSON | 比反查接口更"通用"一点（不少 Next.js/Nuxt 站点会内嵌），比 WebView 轻很多 | 只对"把数据序列化进首屏 HTML"的框架用法有效，用流式 RSC（React Server Components）或纯客户端 fetch 的站点仍然拿不到 |

**建议优先级**：先加"框架内嵌数据脚本探测"（成本低、能顺手复用现有两层策略的框架），把它当作第三层 tier；`rouman5.com` 这类真·纯客户端 fetch 的站点再考虑要不要为它单独反查接口，WebView 方案留到确实出现"大量站点都需要动态渲染"时再投入。

## 缺口 2：启发式本身还比较粗糙，容易在陌生站点上跑偏

`_extractChapterAnchors` / `_extractImageElements`（[`conch_source.dart`](../lib/sources/conch_source/conch_source.dart)）目前的规则很朴素：

- 章节列表：选"直接子元素几乎都是单个 `<a>`"且数量最多的容器。如果某个陌生站点的**广告链接墙**或**标签云**比真正的章节列表链接还多，会选错容器。
- 图片列表：退到全页 `<img>` 扫描，只靠一个关键词黑名单（`logo`/`icon`/`avatar`…）过滤装饰图，遇到关键词没覆盖到的占位图（例如这次的 `/loading.jpg`）或广告图，会被误当成正文图片收进去。
- 没有处理**分页目录**（章节列表分好几页 `?page=2`）——目前只解析当前这一页拿到的链接。
- 没有校验图片 URL 是否"看起来像内容图"（尺寸、宽高比、连续编号规律等），只靠关键词黑名单。

**优化方向**：
- 图片黑名单以外，加一条"URL/文件名规律"校验：正文图基本都是连续编号（`p1.jpg, p2.jpg, ...` 或 `001.webp, 002.webp, ...`），可以用这个规律进一步过滤掉零散的装饰图。
- 章节容器选择时加"链接文本模式"校验（比如是否包含"第N话/章/回"这类数字模式），而不是只看数量。
- 支持读取分页链接（如 `rel="next"` 或页码链接），把多页目录合并解析。

## 缺口 3：诊断日志本身还有截断风险

这次为排查"图片全黑"加了 `debugPrint` 日志（[`conch_source.dart`](../lib/sources/conch_source/conch_source.dart) 的 `_log`），但排查过程中发现：压缩过的整页 HTML 是**一整行没有换行符**的超长字符串，`debugPrint` 依赖换行做分段限流，遇到这种"单行超长"内容时该截就截，实际只捞到了 HTML 的最后一小段，看不到完整原文。

**优化方向**：`_log` 对超长/无换行的内容，应该按固定字节数强制切分（不依赖原文里有没有 `\n`）后逐段 `debugPrint`，或者更彻底地把整页原始 HTML 写到本地临时文件、日志里只打印文件路径——避免依赖 logcat/终端的单行长度限制。

## 缺口 4：解析逻辑完全没有自动化测试覆盖

`test/` 目录目前只有默认的 `widget_test.dart`，`ConchSource`/`MangaDexSource` 的解析、选择器命中/回退、启发式阈值都没有测试保护。这次改动全靠手写脚本临时验证（跑完就删了），下次改动很容易在不知情的情况下破坏某条已经生效的启发式规则。

**优化方向**：以 `raw/index.html` / `raw/page.html`（已知模板）为固定 fixture，再补一份"启发式路径"的合成 fixture（比如就用这次发现的 Next.js 占位图案例整理一份精简版），写进 `test/sources/conch_source_test.dart`，用假的 `HttpClientAdapter` 灌内容、断言解析结果，把这次手工验证过的行为固化下来，防止后续回归。

## 优先级建议

1. **加"框架内嵌数据脚本"探测**（缺口 1 的低成本方案）——直接解决这次复现的 bug 类型，成本可控。
2. **补自动化测试**（缺口 4）——为后续继续调启发式规则兜底，性价比最高，应该尽快做。
3. **图片/章节启发式加规律校验**（缺口 2）——持续性的精度打磨,可以随着遇到新站点逐步补规则。
4. **日志截断修复**（缺口 3）——影响排查效率，成本低，可以顺手做。
5. **WebView 动态渲染兜底**（缺口 1 的重量级方案）——投入最大，等确认"确实有一批站点必须走这条路"再启动。
