#if os(iOS)
import SwiftUI
import UIKit
import VisualLabCore

/// A standalone action bar. All buttons belong to this component.
public final class PreviewActionStrip: UIView {
    private let stack = UIStackView()
    private var order: [PreviewAction] = []
    private var callback: ((PreviewAction) -> Void)?

    public override init(frame: CGRect) {
        super.init(frame: frame)
        stack.axis = .horizontal
        stack.alignment = .fill
        stack.distribution = .fillEqually
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError("Use the programmatic initializer") }

    public func configure(layout: ActionStripLayout, onAction: @escaping (PreviewAction) -> Void) {
        callback = onAction
        let next = layout.visible
        guard next != order else { return }
        order = next
        for view in stack.arrangedSubviews {
            stack.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
        for action in next {
            let button = UIButton(type: .system)
            button.setImage(UIImage(systemName: action.symbol), for: .normal)
            button.tintColor = .label
            button.accessibilityLabel = action.label
            button.accessibilityIdentifier = "preview-action-\(action.rawValue)"
            button.addAction(UIAction { [weak self] _ in
                self?.callback?(action)
            }, for: .touchUpInside)
            stack.addArrangedSubview(button)
        }
    }

    public func reset() {
        configure(layout: ActionStripLayout(supportsDownload: false,
                                           hidden: Set(PreviewAction.allCases)),
                  onAction: { _ in })
        callback = nil
    }
}

private struct ActionStripRepresentable: UIViewRepresentable {
    let layout: ActionStripLayout
    let onAction: (PreviewAction) -> Void

    func makeUIView(context: Context) -> PreviewActionStrip {
        PreviewActionStrip(frame: .zero)
    }

    func updateUIView(_ uiView: PreviewActionStrip, context: Context) {
        uiView.configure(layout: layout, onAction: onAction)
    }

    static func dismantleUIView(_ uiView: PreviewActionStrip, coordinator: ()) {
        uiView.reset()
    }
}

public struct ActionStripLabView: View {
    @State private var supportsDownload = true
    @State private var hidden: Set<PreviewAction> = []
    @State private var lastAction: PreviewAction?

    public init() {}

    private var layout: ActionStripLayout {
        ActionStripLayout(supportsDownload: supportsDownload, hidden: hidden)
    }

    public var body: some View {
        List {
            Section("独立动态操作栏") {
                GeometryReader { geometry in
                    ScrollView(.horizontal, showsIndicators: false) {
                        ActionStripRepresentable(layout: layout) { action in
                            lastAction = action
                        }
                        .frame(width: max(geometry.size.width, CGFloat(layout.minimumWidth)), height: 48)
                    }
                }
                .frame(height: 48)
                Text("可见按钮：\(layout.visible.count)")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
                Text(lastAction.map { "收到点击：\($0.label)" } ?? "点击任一按钮以验证事件")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section("示例配置") {
                Toggle("媒体支持下载", isOn: $supportsDownload)
                ForEach(PreviewAction.allCases, id: \.self) { action in
                    Toggle(action.label, isOn: Binding(
                        get: { !hidden.contains(action) },
                        set: { visible in
                            if visible { hidden.remove(action) }
                            else { hidden.insert(action) }
                        }
                    ))
                    .disabled(action == .download && !supportsDownload)
                }
                Button("恢复默认") {
                    supportsDownload = true
                    hidden.removeAll()
                    lastAction = nil
                }
            }
        }
        .navigationTitle("动态操作栏")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension PreviewAction {
    var label: String {
        switch self {
        case .comment: return "评论"
        case .reshare: return "转发"
        case .favorite: return "点赞"
        case .statistics: return "统计"
        case .save: return "收藏"
        case .download: return "下载"
        case .share: return "分享"
        }
    }

    var symbol: String {
        switch self {
        case .comment: return "bubble.left"
        case .reshare: return "arrow.triangle.2.circlepath"
        case .favorite: return "heart"
        case .statistics: return "chart.bar"
        case .save: return "bookmark"
        case .download: return "arrow.down.to.line"
        case .share: return "square.and.arrow.up"
        }
    }
}
#endif
