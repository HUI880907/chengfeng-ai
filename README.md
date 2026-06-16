# 乘风AI (ChengFengAI)

一款智能对话助手 iOS 应用，支持云端 AI 与本地模式混合使用。

## 功能特性

- 🤖 **多模型支持** - 通义千问云端 API 与 iOS 本地智能切换
- 🌐 **智能降级** - 网络不可用时自动切换到本地模式
- 💬 **对话管理** - 支持多会话，历史记录本地存储
- 🔊 **语音朗读** - 内置文本转语音，可调节语速和音调
- 📋 **剪贴板集成** - 监听剪贴板内容，提供快捷提示
- 📤 **导出分享** - 支持 Markdown / 纯文本格式导出
- 📱 **中文界面** - 完整中文本地化体验

## 技术架构

```
乘风AI/
├── Models/                    # 数据模型
│   ├── Message.swift
│   ├── Conversation.swift
│   ├── Attachment.swift
│   ├── ModelProvider.swift
│   ├── AppSettings.swift
│   ├── APICredential.swift
│   └── UserProfile.swift
├── Services/                  # 业务服务
│   ├── Storage/
│   ├── APIClient/
│   ├── LocalModel/
│   ├── ModelScheduler/
│   ├── Speech/
│   ├── FileInteraction/
│   ├── TokenUsage/
│   └── Export/
├── ViewModels/                # 视图模型
├── Views/                     # 视图组件
│   ├── Chat/
│   ├── Sidebar/
│   ├── Settings/
│   ├── Components/
│   └── Export/
├── Utils/                     # 工具类
├── Assets.xcassets/           # 资源文件
├── ChengFengAIApp.swift       # 应用入口
└── Info.plist                 # 应用配置
```

## 环境要求

- **平台**: iOS 16.0+
- **Swift**: 5.9+
- **Xcode**: 15.0+
- **构建工具**: XcodeGen

## 构建步骤

### 1. 安装依赖

```bash
brew install xcodegen
```

### 2. 生成 Xcode 项目

```bash
cd "d:/开发工具/cheng feng AI"
xcodegen generate
```

### 3. 构建应用

使用 Xcode:

```bash
open 乘风AI.xcodeproj
```

使用命令行:

```bash
xcodebuild build \
  -project "乘风AI.xcodeproj" \
  -scheme "乘风AI" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO
```

### 4. 打包 IPA

```bash
# 构建后在 Payload 目录生成 IPA
mkdir -p Payload
cp -R DerivedData/Build/Products/Release-iphoneos/乘风AI.app Payload/
cd Payload && zip -r ../ChengFengAI.ipa 乘风AI.app && cd ..
```

## GitHub Actions CI/CD

项目已配置完整的 CI 构建流程，每次推送到 main 分支会自动：

1. 生成 Xcode 项目
2. 编译为 iOS 应用
3. 打包 IPA 文件
4. 上传构建产物

CI 配置: `.github/workflows/ci.yml`

## 配置云端 API

在应用的「设置」界面配置通义千问 API Key：

1. 打开「乘风AI」
2. 点击右上角「设置」
3. 在「云端AI配置」处输入 API Key
4. 点击保存

**如何获取 API Key**: 登录阿里云 DashScope控制台，获取 API-KEY

## 核心服务层设计

### ModelScheduler (模型调度器)

智能决定使用云端模型或本地助手：

- 网络检查：NWPathMonitor 实时监控网络状态
- API Key 验证：无有效 Key 自动降级
- 批量文件分析：大文件自动切换本地模式
- 云端失败自动降级：任何云端失败都自动回退

### QwenAPIClient (云端 API 客户端)

- 基于 URLSession async/await 异步请求
- 支持超时和错误处理
- 支持不同模型切换

### IOSLocalModelService (本地模型服务)

- 日期时间识别
- 文件内容摘要
- 问候语识别
- 离线兜底逻辑

## 数据持久化

- **设置数据**：UserDefaults 本地存储
- **对话历史**：写入 JSON 到应用文档目录

## 主题与本地化

- 默认中文 (zh_CN) 界面
- 跟随系统外观模式 (Light/Dark)

## 项目配置

项目使用 `project.yml` 定义（XcodeGen），包括：

- 正确的中文产品名「乘风AI」
- iOS 16.0+ 最低支持
- PRODUCT_BUNDLE_IDENTIFIER: `com.chengfeng.ai`
- 完整资源文件配置

## 注意事项

- Apple Intelligence (iOS 26) 在中国区暂不可用，项目使用独立的云端/本地双模式，与系统级 AI 无关
- 本项目完全基于自实现的服务层架构，可在任意 iOS 16+ 设备运行
