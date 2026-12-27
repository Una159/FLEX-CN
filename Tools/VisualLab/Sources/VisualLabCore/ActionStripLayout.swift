import Foundation

/// An ordered action model for a self-contained preview component.
public enum PreviewAction: String, CaseIterable, Hashable, Sendable {
    case comment, reshare, favorite, statistics, save, download, share
}

public struct ActionStripLayout: Equatable, Sendable {
    public var supportsDownload: Bool
    public var hidden: Set<PreviewAction>

    public init(supportsDownload: Bool, hidden: Set<PreviewAction> = []) {
        self.supportsDownload = supportsDownload
        self.hidden = hidden
    }

    public var visible: [PreviewAction] {
        PreviewAction.allCases.filter { action in
            !hidden.contains(action) && (action != .download || supportsDownload)
        }
    }

    /// Minimum usable touch width; callers can allow horizontal scrolling.
    public var minimumWidth: Double { Double(visible.count) * 44 }
}
