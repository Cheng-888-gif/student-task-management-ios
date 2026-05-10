# StudentTaskApp · 学生任务分析管理系统

这是一个基于 **SwiftUI** 的 iOS 单机 App，完整实现了提供的设计稿中的四组界面：

| 模块 | 主要界面 |
| --- | --- |
| Dashboard（HOME） | 仪表盘 · 新增任务 · Task Breakdown 拆分 |
| Chat（AI 机器人） | 聊天首页 · Re-scheduling Tasks · I'm Listening · Assignment Consultation |
| Analysis（ACHIEVE） | Weekly Summary · Time Analysis · Skill Tree |
| Rewards | Honour 荣誉榜 |

所有数据（任务、子任务、聊天、技能、成就）都写入 App Documents 目录下的 `student_task_app.json`，完全离线可用。

---

## 一、运行要求

- macOS + **Xcode 14.2 或更新版本**
- 目标系统：iOS 16.0+
- 已在 Xcode 14.2 + iPhone 14 模拟器上完成编译验证（`** BUILD SUCCEEDED **`）

## 二、打开并运行

1. 用 Finder 双击 `StudentTaskApp/StudentTaskApp.xcodeproj`（或在 Xcode 中选择 *File → Open*）。
2. 选择 Xcode 顶部运行目标为 **StudentTaskApp** + 任意 iPhone 模拟器（推荐 iPhone 15/16）。
3. `Cmd + R` 运行即可。

首次启动会自动生成演示数据（一个进行中任务、几条已完成任务、技能树、示例成就、一条空会话）。

## 三、主要功能

### 1. Dashboard / 任务管理
- 顶部「In Progress」卡片：点击 **▶ / ⏸** 启停计时器，点击卡片主体进入 Task Breakdown。
- `+` 按钮新增任务：填写描述、类型（Essay / Case Study / Programming…）、预估工时、开始日期、截止日期，点击 *Generate Task* → 系统按类型自动生成子任务并跳转到 Breakdown 界面。
- Completed Tasks 区域：展开查看进度条、子任务状态，可删除任务。

### 2. Task Breakdown
- 显示任务标题、截止日期、估计工时。
- `Start Today` / `Choose Start Date` 选择开始日期。
- 星期条可切换日期高亮。
- 子任务支持点击勾选/取消。
- `Finished` 将任务标记为完成（同时解锁一枚技能叶 + 可能新增荣誉）。
- `Re-Generate Breakdown` 会重新打乱子任务。

### 3. AI 聊天（离线模拟）
- **Chat 首页**：问候语 + 渐变气泡动画 + 两张卡片入口（Tasks Re-scheduling / Assignment Consultation）+ 底部快速输入栏 + 橙色麦克风按钮。
- **Re-scheduling Tasks**：三个快捷入口，点击会自动开启一条带预置提问的新会话。
- **I'm Listening…**：按住麦克风录音 UI（动画球体 + 计时器 + 转写展示）。轻点或长按模拟录制，松开结束；点击 ⤴️ 可把转写文本作为消息发送到一个新会话。
- **Assignment Consultation**：文本聊天、机器人会基于关键词（hello / confused / reschedule / tired 等）返回不同建议；有「Typing…」打字气泡。
- 左上角 History 可查看所有历史会话。

### 4. 作业分析（Weekly / Time / Skill Tree）
- 三页通过右上角胶囊按钮互相跳转。
- **Weekly Summary**：饼图显示任务完成占比 + 分类进度（0/2、1/1 …）。
- **Time Analysis**：饼图显示总学习时间 + 每个分类的渐变色条。
- **Skill Tree**：SwiftUI 绘制的树干 + 3 个主枝（Time Management / Focus / Prioritisation），每个叶子已解锁/未解锁，并显示 Personal Conclusion 的总进度百分比。

### 5. 奖励（Honour）
- 右上角下拉过滤：All / Task Completed / Hard-working / Achievement。
- 三个分类的成就卡片：🏆 完成度、🔥 连续天数、🏆 近 7 日进步速度。
- 任务完成后会自动追加新的成就。

## 四、目录结构

```
StudentTaskApp/
├── StudentTaskApp.xcodeproj/
└── StudentTaskApp/
    ├── App/                # @main 入口
    ├── Models/             # StudyTask / SubTask / ChatMessage / Achievement / SkillBranch
    ├── Store/              # AppStore：状态 + 持久化 + 定时器 + 模拟 AI 回复
    ├── Views/
    │   ├── Root/           # RootTabView 与自定义 TabBar
    │   ├── Components/     # 渐变背景、圆角按钮、甜甜圈图表、色板
    │   ├── Dashboard/      # DashboardView / AddTaskNameView / TaskBreakdownView
    │   ├── Chat/           # ChatHomeView / ReschedulingView / ListeningView / AssignmentConsultationView
    │   ├── Analysis/       # WeeklySummaryView / TimeAnalysisView / SkillTreeView
    │   └── Rewards/        # HonourView
    └── Assets.xcassets/
```

## 五、常见问题

**Q：打开项目时提示 "The workspace does not appear to be a valid Xcode project"？**
A：请确认使用 Xcode 16 或更新版本；本项目采用了 `PBXFileSystemSynchronizedRootGroup`，旧版 Xcode 不支持。

**Q：想清空本地数据重新开始？**
A：在 Xcode 的「Device & Simulators」里删除 App，或直接重置模拟器；下次启动会再次生成演示数据。

**Q：要关联真实 AI 后端怎么做？**
A：在 `AppStore.simulateBotReply(to:in:)` 中把本地逻辑替换成 URLSession 网络请求即可，其余 UI 无需改动。
