# FLEX-CN

**简体中文** · [English](README.en.md)

FLEX-CN 是 [FLEX（Flipboard Explorer）](https://github.com/FLEXTool/FLEX) 的简体中文维护版本，为 iOS 开发者提供中文可视化调试界面。项目基于上游源码维护独立译文，保留原有架构、API 与功能逻辑，适用于本人开发或明确获授权的应用调试环境。

## 汉化与界面

- 一级功能入口、二级分类、三级操作菜单及常用弹窗、输入提示和错误说明。
- 覆盖上游视图层级、布局分析、三维快照、书签与标签页等既有界面。
- 保留类名、方法名、系统 API、配置键、技术标识及动态数据，避免影响原有功能。
- iOS 26 原生液态玻璃工具栏；首次进入调试主菜单时显示白色玻璃汉化声明，黑色文字，5 秒自动关闭，旧版 iOS 使用浅色毛玻璃。

## 上游与维护状态

| 项目 | 当前状态 |
| --- | --- |
| 上游基线 | FLEX 5.22.10 · [dac6130](https://github.com/FLEXTool/FLEX/commit/dac6130e0c7aca0bbf7ff8c0b57ba284776bfdff) |
| 源码静态筛查 | 174 个 Objective-C / Objective-C++ 实现文件、254 个头文件 |
| 本地化补丁 | [三级菜单增量汉化](https://github.com/Una159/FLEX-CN/commit/0c702c762a4d8d1d2f0690663887c6a0e7ce6297) |
| 界面优化 | [浅色玻璃声明弹窗](https://github.com/Una159/FLEX-CN/commit/e81e4bb39229388a0eaf8d09429fd158554626ef) |
| 真机验收 | 最新补丁尚待验证 |

完整的历史译文记录见 [汉化维护记录](LOCALIZATION.zh-Hans.md)。系统生成的日志、异常和应用动态数据不属于固定界面译文；静态筛查不代表运行时百分百覆盖。

## 构建与验证

保留上游 Xcode 工程与 Swift Package Manager 配置。仓库 Actions 采用手动触发的 iOS 模拟器 Debug 编译验证；最新补丁尚未完成真机验收，不将编译成功视为完整兼容性证明。

[构建记录](https://github.com/Una159/FLEX-CN/actions) · [验证配置](.github/workflows/verify.yml) · [Debug SDK 打包](.github/workflows/sdk.yml)

独立的手动 SDK 任务用于生成静态 XCFramework（iOS 真机 arm64 与模拟器 arm64/x86_64），供自有 App 的 Debug 目标链接使用。该任务校验静态库及目标平台，上传 SDK、许可证和源码提交标识；不生成可独立安装或注入的插件。首次 SDK 构建与集成测试尚待验证。

## 独立开发模块

[VisualLab](Tools/VisualLab/README.md) · 中文可视化组件预览与样式实验室。

## 反馈

报告翻译、文本截断或界面显示问题时，请提供项目提交编号、iOS 版本和相关页面截图，避免提交敏感信息。

[提交问题](https://github.com/Una159/FLEX-CN/issues)

## 许可证

保留 FLEX 原始 [LICENSE](LICENSE) 与版权声明。FLEX-CN 是独立维护的中文版，不代表 Flipboard 或 FLEX 官方发布；请勿冒充官方或倒卖免费汉化版本，分发遵循上游许可证。上游许可证禁止将 FLEX 纳入提交 App Store 的应用。

感谢 FLEX 社区及所有上游贡献者。
