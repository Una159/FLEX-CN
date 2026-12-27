#if os(iOS)
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers
import VisualLabCore

/// Edits only the preview document rendered by this view.
/// It does not discover, inspect or modify surrounding application views.
public struct VisualLabView: View {
    @State private var history: PreviewHistory
    @State private var selectedID: String
    @State private var draft: PreviewStyle?
    @State private var isAdjusting = false
    @State private var exporting = false
    @State private var importing = false
    @State private var confirmingReset = false
    @State private var exportFile: PreviewJSONFile?
    @State private var errorMessage: String?

    public init() {
        _history = State(initialValue: PreviewHistory())
        _selectedID = State(initialValue: PreviewDocument.sample.nodes[0].id)
    }

    public init(document: PreviewDocument) throws {
        let validHistory = try PreviewHistory(initial: document)
        _history = State(initialValue: validHistory)
        _selectedID = State(initialValue: document.nodes[0].id)
    }

    private var selection: PreviewNode? {
        history.current.nodes.first { $0.id == selectedID }
    }

    private var activeStyle: PreviewStyle {
        draft ?? selection?.style ?? PreviewStyle()
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                preview
                historyControls
                if let node = selection {
                    editor(node)
                }
                fileControls
            }
            .padding(20)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("VisualLab")
        .navigationBarTitleDisplayMode(.inline)
        .fileExporter(
            isPresented: $exporting,
            document: exportFile,
            contentType: .json,
            defaultFilename: "visual-lab"
        ) { result in
            if case .failure = result { errorMessage = "导出失败，请重试。" }
            exportFile = nil
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
            do {
                let url = try result.get()
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                let handle = try FileHandle(forReadingFrom: url)
                defer { try? handle.close() }
                var data = Data()
                while data.count <= PreviewDocument.maximumBytes {
                    let remaining = PreviewDocument.maximumBytes + 1 - data.count
                    guard let part = try handle.read(upToCount: remaining), !part.isEmpty else { break }
                    data.append(part)
                }
                let document = try PreviewDocument.decoded(from: data)
                draft = nil
                try history.apply(document)
                selectedID = document.nodes[0].id
            } catch {
                errorMessage = "无法导入：文件无效、过大或版本不兼容。"
            }
        }
        .alert("操作未完成", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("确定", role: .cancel) { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
        .confirmationDialog("恢复示例布局？", isPresented: $confirmingReset,
                            titleVisibility: .visible) {
            Button("恢复示例", role: .destructive) {
                draft = nil
                do {
                    try history.apply(.sample)
                    selectedID = PreviewDocument.sample.nodes[0].id
                } catch { errorMessage = "无法恢复示例。" }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("当前配置可通过撤销恢复。")
        }
    }

    private var preview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("实时预览").font(.headline)
            ScrollView(.horizontal, showsIndicators: true) {
                VStack(spacing: 14) {
                    ForEach(history.current.nodes) { node in
                        let style = node.id == selectedID ? activeStyle : node.style
                        Button {
                            commitDraft()
                            selectedID = node.id
                        } label: {
                            sampleNode(node, style: style)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(node.title))
                        .accessibilityHint("选择以编辑外观")
                        .accessibilityAddTraits(node.id == selectedID ? .isSelected : [])
                    }
                }
                .padding(8)
                .frame(minWidth: 300)
            }
            .padding(12)
            .background(Color(uiColor: .secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 16))
            if let node = selection {
                Text("\(node.title) · \(Int(activeStyle.width)) × \(Int(activeStyle.height)) pt")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func sampleNode(_ node: PreviewNode, style: PreviewStyle) -> some View {
        let shape = RoundedRectangle(cornerRadius: CGFloat(style.cornerRadius),
                                     style: .continuous)
        return HStack(spacing: 8) {
            if node.kind == .button {
                Image(systemName: "arrow.right.circle.fill")
            }
            Text(node.title)
                .lineLimit(2)
        }
        .font(.system(size: CGFloat(style.fontSize), weight: node.kind == .card ? .semibold : .regular))
        .foregroundStyle(style.foreground.color)
        .padding(CGFloat(style.padding))
        .frame(width: CGFloat(style.width), height: CGFloat(style.height),
               alignment: node.kind == .card ? .leading : .center)
        .background(style.background.color, in: shape)
        .clipShape(shape)
        .opacity(style.opacity)
        .overlay {
            shape.strokeBorder(node.id == selectedID ? Color.accentColor : .clear, lineWidth: 2)
        }
    }

    private var historyControls: some View {
        HStack {
            Button {
                draft = nil
                _ = history.undo()
                repairSelection()
            } label: {
                Label("撤销", systemImage: "arrow.uturn.backward")
            }
            .disabled(!history.canUndo)
            Spacer()
            Button {
                draft = nil
                _ = history.redo()
                repairSelection()
            } label: {
                Label("重做", systemImage: "arrow.uturn.forward")
            }
            .disabled(!history.canRedo)
            Spacer()
            Button("恢复示例") { confirmingReset = true }
        }
        .buttonStyle(.bordered)
        .font(.subheadline)
    }

    private func editor(_ node: PreviewNode) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("外观参数").font(.headline)
                Spacer()
                Text(node.title).foregroundStyle(.secondary).font(.subheadline)
            }
            number("宽度", key: \.width, range: 44...480, step: 1)
            number("高度", key: \.height, range: 44...240, step: 1)
            number("圆角", key: \.cornerRadius, range: 0...64, step: 1)
            number("内边距", key: \.padding, range: 0...40, step: 1)
            number("字号", key: \.fontSize, range: 12...36, step: 1)
            number("不透明度", key: \.opacity, range: 0.1...1, step: 0.05,
                   percentage: true)
            Divider()
            tonePicker("文字颜色", key: \.foreground)
            tonePicker("背景颜色", key: \.background)
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 14))
    }

    private func number(_ label: String, key: WritableKeyPath<PreviewStyle, Double>,
                        range: ClosedRange<Double>, step: Double,
                        percentage: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                Spacer()
                Text(percentage
                     ? "\(Int((activeStyle[keyPath: key] * 100).rounded()))%"
                     : "\(Int(activeStyle[keyPath: key])) pt")
                    .font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
            }
            Slider(value: Binding(
                get: { activeStyle[keyPath: key] },
                set: { value in
                    var next = activeStyle
                    next[keyPath: key] = value
                    draft = next
                    if !isAdjusting { commitDraft() }
                }
            ), in: range, step: step, onEditingChanged: { editing in
                isAdjusting = editing
                if !editing { commitDraft() }
            })
            .accessibilityLabel(Text(label))
        }
    }

    private func tonePicker(_ label: String, key: WritableKeyPath<PreviewStyle, PreviewTone>) -> some View {
        Picker(label, selection: Binding(
            get: { activeStyle[keyPath: key] },
            set: { value in
                var next = activeStyle
                next[keyPath: key] = value
                draft = next
                commitDraft()
            }
        )) {
            ForEach(PreviewTone.allCases, id: \.self) { tone in
                Text(tone.label).tag(tone)
            }
        }
        .pickerStyle(.menu)
    }

    private var fileControls: some View {
        HStack(spacing: 12) {
            Button {
                commitDraft()
                do {
                    exportFile = PreviewJSONFile(data: try history.current.encoded())
                    exporting = true
                } catch { errorMessage = "无法生成配置文件。" }
            } label: {
                Label("导出配置", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            Button {
                commitDraft()
                importing = true
            } label: {
                Label("导入配置", systemImage: "square.and.arrow.down")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }

    private func commitDraft() {
        guard let next = draft else { return }
        draft = nil
        do { try history.setStyle(id: selectedID, style: next) }
        catch { errorMessage = "参数超出支持范围。" }
    }

    private func repairSelection() {
        if selection == nil { selectedID = history.current.nodes[0].id }
    }
}

private struct PreviewJSONFile: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        guard let contents = configuration.file.regularFileContents,
              contents.count <= PreviewDocument.maximumBytes else {
            throw PreviewError.fileTooLarge
        }
        data = contents
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

private extension PreviewTone {
    var color: Color {
        switch self {
        case .slate: return Color(red: 0.24, green: 0.30, blue: 0.37)
        case .paper: return Color(white: 0.96)
        case .ink: return Color(white: 0.12)
        case .blue: return Color(red: 0.12, green: 0.37, blue: 0.78)
        case .red: return Color(red: 0.73, green: 0.13, blue: 0.25)
        case .green: return Color(red: 0.10, green: 0.49, blue: 0.32)
        case .amber: return Color(red: 0.91, green: 0.65, blue: 0.18)
        }
    }

    var label: String {
        switch self {
        case .slate: return "石板灰"
        case .paper: return "纸白"
        case .ink: return "墨黑"
        case .blue: return "蓝色"
        case .red: return "红色"
        case .green: return "绿色"
        case .amber: return "琥珀"
        }
    }
}
#if DEBUG
struct VisualLabView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack { VisualLabView() }
    }
}
#endif
#endif
