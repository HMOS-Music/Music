# 🎵 音乐 — HarmonyOS 音乐播放器

> HarmonyOS NEXT 音乐播放器 — 基于 NeteaseCloudMusic API

[![HarmonyOS](https://img.shields.io/badge/HarmonyOS-NEXT-blue)](https://www.harmonyos.com)
[![SDK](https://img.shields.io/badge/SDK-6.0_(API_24)-green)](https://developer.huawei.com)
[![Language](https://img.shields.io/badge/language-ArkTS-orange)](#)
[![License](https://img.shields.io/badge/license-MIT-lightgrey)](#)

---

## ✨ 功能特性

- 🎧 **在线音乐播放** — 搜索、播放、收藏海量曲库
- 📋 **歌单管理** — 创建/收藏歌单、日推、排行榜、心动模式
- 🎙️ **私人 FM / 电台** — 个性化音乐推荐
- 📱 **手机验证码登录** — 手机号 + 短信验证码
- 📷 **二维码扫码登录** — 自动轮询，扫码即登
- 🎤 **实时歌词** — 滚动歌词、翻译/罗马音切换
- ❤️ **我的喜欢** — 收藏歌曲列表，支持批量播放
- 🆕 **新歌推荐** — 首页最新音乐推荐
- 🔥 **热门推荐** — 首页推荐资源
- 📦 **本地曲库** — 支持 MP3 / FLAC 本地上传
- 👤 **用户中心** — 个人资料、订阅统计、VIP 标识
- ⏱️ **定时关闭** — 播放倒计时自动停止
- 🎨 **液体玻璃 UI** — 磨砂模糊效果
- 📐 **多设备适配** — Phone / Tablet / 2in1 / Car

## 🏗️ 项目架构

```
entry/src/main/ets/
├── api/                    # 网络 API 接口
│   ├── recommendApi.ets    # 推荐 (热门推荐/新歌推荐/首页发现)
│   ├── userApi.ets         # 用户 (详情/账户/订阅/等级/记录)
│   ├── songApi.ets         # 歌曲 (搜索/播放/详情/喜欢/心动)
│   ├── playListApi.ets     # 歌单 (列表/歌曲/订阅/个性化推荐)
│   ├── topListApi.ets      # 排行榜
│   └── loginApi.ets        # 登录 (状态/手机/扫码/登出)
├── common/
│   ├── constants/          # 常量 (API 地址, UI 尺寸, 颜色, AppStorage 键名)
│   ├── entities/           # 数据实体 (Song, Album, PlayList, User, Lyric ...)
│   ├── functions/          # 业务逻辑 (播放控制, 歌单操作, 收藏, 设置)
│   ├── model/              # 数据模型 (枚举, 页面路由, 参数接口)
│   ├── utils/              # 工具类 (网络/文件/播放器/数据库/断点适配)
│   └── view/               # 主视图
│       ├── Explore.ets     # 发现页 (快捷入口/热门推荐/歌单/新歌/排行榜/本地)
│       ├── Me.ets          # 我的 (资料卡片+我的喜欢/本地曲库/设置)
│       └── IndexRecommend.ets  # 顶部快捷入口
├── components/             # 可复用组件
│   ├── cards/              # 卡片 (SongCard/PersonalizedCard/TopListItemCard/NewSongCard)
│   ├── buttons/            # 按钮
│   ├── sheets/             # 底部弹窗
│   ├── skeleton/           # 骨架屏
│   └── play/               # 播放器组件 (BottomBar/Lyric/Control)
├── entryability/           # 应用入口
└── pages/                  # 所有页面
    ├── Index.ets           # 主页 (Navigation + Tabs)
    ├── art/                # 专辑/歌手页
    ├── list/               # 评论/排行榜页
    ├── local/              # 本地音乐页
    ├── login/              # 登录页 (手机验证码 / 扫码登录)
    ├── lyrics/             # 歌词页 / 悬浮歌词
    ├── playlist/           # 歌单/云盘/日推/DJ电台
    ├── search/             # 搜索页
    ├── settings/           # 设置页 (播放/界面/歌词/缓存/关于/隐私/我的喜欢)
    └── web/                # WebView
```

## 🔑 核心模块

| 模块 | 文件 | 说明 |
|------|------|------|
| 播放控制 | `playControl.ets` | 播放、暂停、上下曲、进度控制 |
| 播放队列 | `PlayQueue.ets` | 当前播放列表管理 |
| 推荐 API | `recommendApi.ets` | 热门推荐、新歌推荐、首页发现 |
| 用户 API | `userApi.ets` | 用户详情、订阅数量、播放记录、资料更新 |
| 网络请求 | `RequestUtil.ets` | Axios 封装，拦截器自动处理 Cookie / RealIP |
| 播放器 | `AVPlayerUtils.ets` | 鸿蒙 AVPlayer 封装 |
| 歌词解析 | `LyricUtils.ets` | 歌词解析、翻译/罗马音切换 |
| 断点适配 | `BreakpointUtils.ets` | 多设备屏幕尺寸适配 |

## 🔐 登录方式

| 方式 | 页面 | 说明 |
|------|------|------|
| 📱 手机验证码 | `PhoneEmailLogin.ets` | +86 手机号 + 短信验证码 |
| 📷 二维码扫码 | `QrCodeLogin.ets` | 自动生成二维码，每 3 秒轮询状态，扫码确认后自动登录 |

## 🌐 API 后端

| 项目 | 说明 |
|------|------|
| 基础地址 | `https://neteaseapi.gksm.store` |
| API 版本 | [NeteaseCloudMusic API](https://github.com/Binaryify/NeteaseCloudMusicApi) Enhanced v4.35.1 |

## 📦 依赖

| 依赖 | 用途 |
|------|------|
| `@ohos/axios` | HTTP 网络请求 |
| `@pura/harmony-utils` | 鸿蒙工具集 (日志/Toast/弹窗/剪贴板) |
| `@pie/lazy-data` | 懒加载数据源 (LazyForEach) |
| `@pura/picker_utils` | 文件选择器 |
| `@sj/mediacache` | 媒体缓存 |
| `@hw-agconnect/ui-skeleton` | 骨架屏组件 |
| `@hadss/super_fast_file_trans` | 文件传输 |

## 🛠️ 技术栈

| 类别 | 详情 |
|------|------|
| 开发语言 | ArkTS |
| 最低兼容 SDK | 5.0.5 (API 17) |
| 目标 SDK | 6.0.0 (API 24) |
| 系统要求 | HarmonyOS NEXT 5.0+ |
| 构建工具 | hvigor |
| 应用 ID | `com.hmos.music` |
| 应用名称 | 音乐 (Music) |
| 当前版本 | 1.0.0 (10000) |

## 🚀 构建运行

### 前提条件

- [DevEco Studio](https://developer.huawei.com/consumer/cn/deveco-studio/) 5.0.3+
- HarmonyOS NEXT 设备或模拟器 (API 24)

### 步骤

```bash
# 1. 克隆项目
git clone https://github.com/HMOS-Music/Music.git

# 2. 用 DevEco Studio 打开项目目录

# 3. 签名配置
#    项目默认使用自动签名。如需自定义签名：
#    修改 build-profile.json5 中的 signingConfigs

# 4. 构建运行
#    点击 DevEco Studio 中的 Run 按钮，选择目标设备
```

## 📐 设备适配

- 📱 **Phone** (手机) — 竖屏/横屏
- 📋 **Tablet** (平板) — 分栏布局
- 💻 **2in1** (折叠屏/PC) — 自适应宽屏

## 🔒 权限

| 权限 | 用途 |
|------|------|
| `ohos.permission.INTERNET` | 网络访问 |
| `ohos.permission.KEEP_BACKGROUND_RUNNING` | 后台播放 |
| `ohos.permission.VIBRATE` | 触觉反馈 |

## 📄 隐私

隐私政策已内置于应用。详细信息请查看应用内「设置 → 隐私政策」。

## 📝 License

MIT License

---

<p align="center">Made with ❤️ for HarmonyOS</p>
