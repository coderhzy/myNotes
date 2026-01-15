# 个人时间线笔记 - 设计文档

## 概述

一个类似 X/Twitter 的个人笔记应用，支持发布短笔记、图片和标签，按时间线浏览。纯本地存储，使用 SwiftUI + SwiftData，目标平台 iOS 17+。

## 核心需求

- 笔记内容：文字 + 最多 4 张图片
- 标签：正文中 `#标签` 自动识别
- 浏览：单栏时间线，最新在上
- 交互：点击进详情页，支持编辑和删除
- 搜索：关键词搜索 + 标签筛选
- 存储：SwiftData + 图片存沙盒目录

## 数据模型

```swift
// Note (笔记)
@Model
final class Note {
    var id: UUID
    var content: String          // 正文内容
    var imagePaths: [String]     // 图片路径数组（最多4个）
    var createdAt: Date          // 创建时间
    var updatedAt: Date          // 更新时间
    var tags: [Tag]              // 关联标签（多对多）
}

// Tag (标签)
@Model
final class Tag {
    var id: UUID
    var name: String             // 标签名（唯一）
    var notes: [Note]            // 关联的笔记（多对多）
}
```

标签从正文中解析后自动创建/关联，不需要用户手动管理。删除笔记时自动清理无引用的标签。

## 页面结构

```
App
├── 主页 (TimelineView)
│   ├── 搜索栏（关键词搜索）
│   ├── 标签筛选栏（热门标签横向滚动）
│   ├── 笔记列表（按时间倒序）
│   │   └── NoteCard: 内容预览 + 缩略图 + 标签 + 时间
│   └── 右下角浮动按钮 → 新建笔记
│
├── 详情页 (NoteDetailView)
│   ├── 完整内容（标签可点击）
│   ├── 图片画廊（点击可全屏查看）
│   ├── 时间信息
│   └── 工具栏：编辑 / 删除
│
├── 编辑页 (NoteEditorView)
│   ├── 文本输入框
│   ├── 图片选择区（相册选择，最多4张）
│   ├── 已选图片预览（可删除）
│   └── 发布按钮
│
└── 标签详情页 (TagDetailView)
    └── 显示该标签下的所有笔记
```

导航采用 NavigationStack，整体保持简洁的单层结构。

## 技术实现

### 图片管理
- 存储位置：`Documents/NoteImages/{noteId}/{uuid}.jpg`
- 选择图片后压缩为 JPEG（质量 0.8），保存到沙盒
- 删除笔记时同步删除对应图片文件夹
- 使用 `PhotosPicker`（iOS 16+ 原生组件）选择图片

### 标签解析
- 正则匹配：`#[\u4e00-\u9fa5\w]+`（支持中文、英文、数字）
- 保存笔记时解析正文，自动创建/关联标签
- 编辑笔记时重新解析，更新标签关联

### 搜索实现
- 关键词搜索：SwiftData 的 `#Predicate` 配合 `content.contains()`
- 标签筛选：通过 Tag 的关系查询关联笔记
- 两者可组合使用

### 列表性能
- 使用 `LazyVStack` 实现懒加载
- 图片缩略图异步加载，避免阻塞主线程

## 代码结构

```
myNotes/
├── myNotesApp.swift              // 入口，配置 ModelContainer
├── Models/
│   ├── Note.swift                // 笔记模型
│   └── Tag.swift                 // 标签模型
├── Views/
│   ├── Timeline/
│   │   ├── TimelineView.swift    // 主页时间线
│   │   └── NoteCardView.swift    // 笔记卡片
│   ├── Detail/
│   │   ├── NoteDetailView.swift  // 笔记详情
│   │   └── ImageGalleryView.swift// 图片画廊/全屏查看
│   ├── Editor/
│   │   └── NoteEditorView.swift  // 新建/编辑笔记
│   └── Tag/
│       └── TagDetailView.swift   // 标签详情页
├── Services/
│   └── ImageStorageService.swift // 图片存储管理
└── Utilities/
    └── TagParser.swift           // 标签解析工具
```
