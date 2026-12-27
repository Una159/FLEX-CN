import Foundation

public enum PreviewKind: String, Codable, CaseIterable, Sendable {
    case text, button, card
}

public enum PreviewTone: String, Codable, CaseIterable, Sendable {
    case slate, paper, ink, blue, red, green, amber
}

public struct PreviewStyle: Codable, Equatable, Sendable {
    public var width: Double
    public var height: Double
    public var cornerRadius: Double
    public var opacity: Double
    public var padding: Double
    public var fontSize: Double
    public var foreground: PreviewTone
    public var background: PreviewTone

    public init(width: Double = 280, height: Double = 72,
                cornerRadius: Double = 16, opacity: Double = 1,
                padding: Double = 12, fontSize: Double = 17,
                foreground: PreviewTone = .ink, background: PreviewTone = .paper) {
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius
        self.opacity = opacity
        self.padding = padding
        self.fontSize = fontSize
        self.foreground = foreground
        self.background = background
    }

    public func validate() throws {
        let constraints: [(String, Double, ClosedRange<Double>)] = [
            ("width", width, 44...480), ("height", height, 44...240),
            ("cornerRadius", cornerRadius, 0...64), ("opacity", opacity, 0.1...1),
            ("padding", padding, 0...40), ("fontSize", fontSize, 12...36)
        ]
        for (name, value, range) in constraints {
            guard value.isFinite, range.contains(value) else {
                throw PreviewError.invalidStyle(name)
            }
        }
    }
}

public struct PreviewNode: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var kind: PreviewKind
    public var title: String
    public var style: PreviewStyle

    public init(id: String, kind: PreviewKind, title: String, style: PreviewStyle = .init()) {
        self.id = id
        self.kind = kind
        self.title = title
        self.style = style
    }
}

public enum PreviewError: Error, Equatable {
    case unsupportedVersion(Int)
    case invalidNodeCount
    case invalidNodeID
    case duplicateNodeID
    case invalidTitle
    case invalidStyle(String)
    case unknownNode
    case fileTooLarge
}

public struct PreviewDocument: Codable, Equatable, Sendable {
    public static let currentVersion = 1
    public static let maximumBytes = 65536
    public var version: Int
    public var nodes: [PreviewNode]

    public init(version: Int = PreviewDocument.currentVersion, nodes: [PreviewNode]) {
        self.version = version
        self.nodes = nodes
    }

    public func validate() throws {
        guard version == Self.currentVersion else { throw PreviewError.unsupportedVersion(version) }
        guard (1...24).contains(nodes.count) else { throw PreviewError.invalidNodeCount }
        var ids = Set<String>()
        for node in nodes {
            guard (1...64).contains(node.id.utf8.count),
                  node.id.unicodeScalars.allSatisfy({
                      CharacterSet.alphanumerics.contains($0) || $0 == "-" || $0 == "_"
                  }) else { throw PreviewError.invalidNodeID }
            guard ids.insert(node.id).inserted else { throw PreviewError.duplicateNodeID }
            guard (1...100).contains(node.title.count), node.title.utf8.count <= 512,
                  !node.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            else { throw PreviewError.invalidTitle }
            try node.style.validate()
        }
    }

    public func encoded() throws -> Data {
        try validate()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(self)
        guard data.count <= Self.maximumBytes else { throw PreviewError.fileTooLarge }
        return data
    }

    public static func decoded(from data: Data) throws -> Self {
        guard data.count <= maximumBytes else { throw PreviewError.fileTooLarge }
        let document = try JSONDecoder().decode(Self.self, from: data)
        try document.validate()
        return document
    }

    public static let sample = PreviewDocument(nodes: [
        PreviewNode(id: "heading", kind: .text, title: "页面标题",
                    style: PreviewStyle(width: 280, height: 52, cornerRadius: 10,
                                        fontSize: 24, foreground: .ink, background: .paper)),
        PreviewNode(id: "action", kind: .button, title: "主要操作",
                    style: PreviewStyle(width: 280, height: 52, cornerRadius: 18,
                                        fontSize: 17, foreground: .paper, background: .blue)),
        PreviewNode(id: "card", kind: .card, title: "内容卡片",
                    style: PreviewStyle(width: 280, height: 100, cornerRadius: 20,
                                        fontSize: 18, foreground: .paper, background: .slate))
    ])
}
