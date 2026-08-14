# 图片缓存逻辑

本文档梳理 `webtoapp` 中漫画图片的缓存机制：数据从哪里来、缓存在哪、什么时候写入、什么时候清空。

## 三层缓存

图片其实有**三层**独立的存储，容易混淆，先分清楚：

| 层 | 存的是什么 | 存在哪 | 由谁管理 |
|---|---|---|---|
| **元数据层**（DB） | 每张图片的 `url` / `referer` / `headers` / 排序 | SQLite（`ComicImages` 表，`app_database.dart`） | `AppDatabase` |
| **字节层**（磁盘文件缓存） | 图片本体的二进制数据 | 本地磁盘（`flutter_cache_manager` 的默认缓存目录） | `CacheManager`（`DefaultCacheManager()`） |
| **位图层**（内存） | **解码后**的 RGBA 位图 | 进程内存 | Flutter 全局 `PaintingBinding.instance.imageCache` |

前两层管的是"要不要重新联网下载"，第三层管的是**滚动流不流畅**——字节全在磁盘上，位图层照样会卡。见下面「位图层」一节。

关键点：`ChapterImageRepository` 用的 `CacheManager` 和页面上 `CachedNetworkImage` 组件用的是**同一个默认缓存实例**，都以图片 `url` 作为 key。所以：

- 只要 URL 相同，`ChapterImageRepository` 预下载过的字节，`CachedNetworkImage` 渲染时会直接命中，不会重新请求。
- 反过来，只要调用 `CacheManager.removeFile(url)` 清掉了字节缓存，即使 DB 里还留着这条图片的 URL 记录，下次渲染也要重新联网下载。

```mermaid
flowchart LR
    subgraph DB["元数据层 · SQLite"]
        CI["ComicImages 表<br/>url / referer / headers / order"]
    end
    subgraph FS["字节层 · 磁盘文件缓存"]
        CM["CacheManager<br/>(DefaultCacheManager)"]
    end
    CIR["ChapterImageRepository"] -- "写入图片记录" --> CI
    CIR -- "downloadFile / removeFile" --> CM
    CNI["CachedNetworkImage<br/>(阅读页渲染)"] -- "按 url 读取/下载" --> CM
    CI -- "提供 url 列表" --> CNI
```

## 位图层：解码宽度与内存淘汰

Flutter 的 `imageCache` 是**全局单例**，默认上限 1000 张 / 100 MiB（`image_cache.dart`），key 是 `ImageProvider`。它和上面两层完全独立：磁盘缓存清得再干净，也不影响这里；反过来，图片字节早就下好了，位图层照样能卡。

两个约束由 [`reader_image_cache.dart`](../lib/core/images/reader_image_cache.dart) 统一管理：

- **按屏幕宽度解码**。漫画原图常见 1500×2000，全分辨率解码后单张约 12 MB，100 MiB 只装得下 8 张，一章 30 页滚动时就会不停淘汰 + 重解码。阅读页用 `BoxFit.fitWidth` 排版，比屏幕宽的像素纯属浪费，所以传 `memCacheWidth = 屏宽 × devicePixelRatio`。
- **换章时显式淘汰**。`ChapterReaderPage.dispose()` 把本章所有图片逐出 `imageCache`；`_evictChapterImages()` 在清磁盘字节的同时也清内存位图。否则上一章的位图会以 LRU 条目的形式继续占着那 100 MiB，把当前章正在看的页面挤出去。

⚠️ **两条路径必须用同一个 key**：`memCacheWidth` 会把 provider 包一层 `ResizeImage`（在 `octo_image` 里做的），`imageCache` 的 key 因此变了——直接调 `CachedNetworkImage.evictFromCache(url)` **会静默地淘汰不到任何东西**。所以渲染和淘汰都走 `ReaderImageCache`，由它保证 key 一致（并记录用过的每个解码宽度，屏幕旋转后老 key 也能清掉）。

书架封面走的是同一个 `imageCache`，但数量少、尺寸小，未做特殊处理。

## 打开章节时：加载图片

`ChapterReaderPage._open()` 调用 `ChapterImageRepository.loadImages()`：

```mermaid
flowchart TD
    A["打开章节"] --> B{"DB 中已有该章节<br/>的图片记录？"}
    B -- "是（且非强制重解析）" --> C["直接返回 DB 记录<br/>(不发网络请求元数据)"]
    B -- "否 / forceReparse" --> D["调用 source.parseChapterImages<br/>解析出图片 URL 列表"]
    D --> E["写入 ComicImages 表<br/>(replaceChapterImages)"]
    E --> F["标记章节 parseStatus = parsed"]
    C --> G["ScrollablePositionedList 渲染<br/>每张图用 CachedNetworkImage"]
    F --> G
    G --> H{"CacheManager 中<br/>已有该 url 的字节？"}
    H -- "是" --> I["直接显示，无网络请求"]
    H -- "否" --> J["下载图片字节并写入<br/>CacheManager 磁盘缓存，再显示"]
```

**注意**：这一步只解析/缓存"当前打开的这一章"，不会批量预解析整本漫画（见仓库注释 "Never called for a whole comic at once"）。

## 停留结算（settle）：预取下一章 + 淘汰更早章节

阅读页在滚动到某一章节并**停留满 10 秒**（`_settleDelay`）后，才认为用户"定"在这一章，触发 `ChapterImageRepository.onChapterSettled()`：

```mermaid
sequenceDiagram
    participant Reader as ChapterReaderPage
    participant Timer as 10s 定时器
    participant Repo as ChapterImageRepository
    participant DB as AppDatabase
    participant Cache as CacheManager

    Reader->>Timer: 打开章节后启动
    Note over Timer: 若中途翻章会被取消重置<br/>（防止快速翻页触发无意义下载）
    Timer-->>Repo: 10s 后触发 onChapterSettled(comic, chapter)
    Repo->>DB: getChapters(comicId)
    DB-->>Repo: 按 chapterOrder 排序的章节列表
    loop 往前最多 10 章（_evictLookbackChapters）
        Repo->>DB: getChapterImages(chapterId)
        Repo->>Cache: removeFile(url) 逐张淘汰字节缓存
        Repo->>Repo: ReaderImageCache.evictUrl(url) 清内存位图
    end
    alt 存在下一章
        Repo->>Repo: loadImages(下一章) 解析/写 DB
        Repo->>Cache: downloadFile(url) 预下载下一章每张图
    end
```

效果：磁盘上任意时刻大致只保留 **"当前章 + 下一章"** 的图片字节，更早章节的字节被清空（但 DB 里的图片 URL 记录、章节已读状态都保留，下次重新打开还能秒读记录、按需重新下载字节）。

淘汰只往前扫 `_evictLookbackChapters`（10）章，不是扫到第一章：更早的章节在用户读过去的时候就已经淘汰过了，每次结算都全量重扫的话，读到第 300 章就要在主 isolate 上串行做 300 次查询加上千次 `removeFile`，而这恰好发生在用户正在滚动的时候。

## 手动清空：归档 / 删除漫画

除了阅读时的自动淘汰，还有两个用户手动触发的**整本漫画级**缓存清空入口，都在 `ComicDetailPage` 的 AppBar：

```mermaid
flowchart TD
    subgraph Archive["归档（📦 图标）"]
        A1["点击归档"] --> A2["确认对话框"]
        A2 -- "确认" --> A3["setArchived(comicId, true)<br/>DB: isArchived=1，从书架列表隐藏"]
        A3 --> A4["evictComicImages(comicId)<br/>清空该漫画所有章节的字节缓存"]
        A4 --> A5["DB 记录/已读进度保留<br/>可在「已归档」页取消归档"]
    end

    subgraph Delete["删除（🗑 图标）"]
        D1["点击删除"] --> D2["确认对话框（不可撤销）"]
        D2 -- "确认" --> D3["evictComicImages(comicId)<br/>先清字节缓存<br/>（章节表级联删除前必须先做，<br/>否则查不到有哪些图片）"]
        D3 --> D4["deleteComic(comicId)<br/>级联删除 Comics→Chapters→ComicImages"]
        D4 --> D5["返回书架"]
    end
```

`evictComicImages(comicId)` 的实现很简单：查出这本漫画的所有章节，对每一章调用和"停留结算"淘汰逻辑相同的 `_evictChapterImages()`（逐张 `removeFile`）。

**顺序上的一个关键细节**：删除漫画时必须**先淘汰缓存、再删数据库**——因为 `Chapters` 对 `Comics` 是级联删除（`onDelete: KeyAction.cascade`），`ComicImages` 又对 `Chapters` 级联删除，一旦 `deleteComic` 执行完，章节和图片记录已经从 DB 消失，再想按 `comicId` 查图片 URL 列表来淘汰缓存就晚了。

## 涉及的文件

| 文件 | 职责 |
|---|---|
| [`chapter_image_repository.dart`](../lib/features/reader/data/chapter_image_repository.dart) | 缓存逻辑核心：加载/解析、预取、淘汰（章节级 + 整本漫画级） |
| [`app_database.dart`](../lib/core/database/app_database.dart) | `ComicImages` 表的增删查（元数据层，不碰字节） |
| [`chapter_reader_page.dart`](../lib/features/reader/presentation/chapter_reader_page.dart) | 触发加载（`_open`）与停留结算（10s 定时器 → `onChapterSettled`） |
| [`comic_detail_page.dart`](../lib/features/comic_detail/presentation/comic_detail_page.dart) | 归档 / 删除的用户入口，调用 `evictComicImages` |
| [`reader_image_cache.dart`](../lib/core/images/reader_image_cache.dart) | 位图层：解码宽度 + 内存淘汰，保证渲染/淘汰用同一个 `imageCache` key |

## 已知的边界情况（未覆盖的缓存）

- 漫画**封面图**（`comic.coverUrl`，书架网格里用 `CachedNetworkImage` 直接渲染）走的是同一个 `DefaultCacheManager`，但归档/删除时**不会**主动淘汰封面的字节缓存——目前只清了正文章节图片。数据量通常很小，暂未处理，如需要可以在 `evictComicImages` 里追加 `_cacheManager.removeFile(comic.coverUrl)`。
- `_prefetchChapter` 是 best-effort：预取失败会被静默吞掉，阅读器届时会退回到按需加载，不影响主流程。
