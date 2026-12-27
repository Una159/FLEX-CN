import SwiftUI
import VisualLabUI
#if DEBUG
import FLEX
#endif

@main
struct VisualLabDemoApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                DemoHome()
            }
        }
    }
}

private struct DemoHome: View {
    @State private var enabled = false
    @State private var level = 0.5

    var body: some View {
        List {
            Section("开发工具") {
                #if DEBUG
                Button {
                    FLEXManager.shared.showExplorer()
                } label: {
                    Label("FLEX-CN 中文调试工具", systemImage: "wrench.and.screwdriver")
                }
                .accessibilityIdentifier("open-flex-cn")
                #endif
                NavigationLink {
                    VisualLabView()
                } label: {
                    Label("组件外观实验室", systemImage: "slider.horizontal.3")
                }
                .accessibilityIdentifier("open-visual-lab")
                NavigationLink {
                    ActionStripLabView()
                } label: {
                    Label("动态操作栏实验", systemImage: "rectangle.split.3x1")
                }
                .accessibilityIdentifier("open-action-strip")
            }
            Section("本地示例控件") {
                Toggle("示例开关", isOn: $enabled)
                VStack(alignment: .leading, spacing: 8) {
                    Text("示例进度")
                    Slider(value: $level, in: 0...1)
                    ProgressView(value: level)
                }
                Text("示例数据仅保存在当前页面，不包含真实账户或网络请求。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("VisualLab")
        .accessibilityIdentifier("demo-home")
    }
}
