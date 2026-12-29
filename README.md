# FLEX-CN

**简体中文** · [English](README.en.md)

FLEX-CN 是基于 [FLEX（Flipboard Explorer）](https://github.com/FLEXTool/FLEX) 的简体中文维护分支，为 iOS 应用开发者提供应用内可视化调试界面。

本项目专注于界面本地化，保留上游架构、API 和功能逻辑，不额外引入运行时调试机制。适用于自有应用及明确授权的开发调试环境。

## 功能概览

- 视图层级浏览、控件属性查看与布局分析
- 三维视图快照与图片预览
- 书签、标签页及通用快捷操作
- 日志、网络信息与数据查看界面
- 对象信息、技术元数据及配置界面

## 汉化状态

以 FLEX **5.22.10** 为基线，已对 174 个 Objective-C / Objective-C++ 实现文件进行集中审查，累计修改 72 个源码文件、555 处显示文字（截至提交 [baa7b1d](https://github.com/Una159/FLEX-CN/commit/baa7b1d)）。

本轮已对一级入口、二级分类、三级操作与提示进行增量复核，补齐对象编辑器、排序、日志操作、网络分类等显示文案。静态筛查覆盖 174 个实现文件和 254 个头文件；新增补丁及真机验收范围见维护记录。

类名、方法名、API 名称、配置键、技术标识符及动态数据保留原有含义。系统生成的日志和异常信息不保证中文显示。完整界面覆盖率与真机兼容性仍需验证。

详细记录见 [汉化维护记录](LOCALIZATION.zh-Hans.md)。

## 构建与验证

保持上游 Xcode 工程和 Swift Package Manager 配置。GitHub Actions 用于检查原有框架的 iOS 模拟器 Debug 编译。

- [构建记录](https://github.com/Una159/FLEX-CN/actions)
- [编译验证配置](.github/workflows/verify.yml)
- [上游使用文档](https://github.com/FLEXTool/FLEX/blob/dac6130e0c7aca0bbf7ff8c0b57ba284776bfdff/README.md)

当前尚未公布经真机验收的独立发行版。源码编译通过不代表所有界面及系统版本都已兼容。

## 维护与反馈

采用独立维护的中文译文，逐步同步上游修复。反馈翻译问题时，请附上 FLEX-CN 提交编号、iOS 版本、相关页面截图及预期译文。请勿在公开 issue 中提交账户、令牌或其他敏感信息。

[提交问题](https://github.com/Una159/FLEX-CN/issues)

## 许可证与致谢

FLEX 由 Flipboard 与 FLEX 社区开发。本项目保留原始 [LICENSE](LICENSE) 及上游版权声明，并遵守其中的分发限制。FLEX 使用了私有 API，其许可证明确禁止将其包含在提交 App Store 的应用中。

感谢所有上游贡献者。FLEX-CN 为独立维护版本，不代表上游官方发布。

## 独立开发模块

[VisualLab](Tools/VisualLab/README.md) · 中文可视化组件预览与样式实验室。
