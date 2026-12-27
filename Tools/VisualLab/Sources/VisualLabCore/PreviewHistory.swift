import Foundation

/// A bounded, in-memory history of explicitly supplied preview documents.
public struct PreviewHistory: Sendable {
    public private(set) var current: PreviewDocument
    public let capacity: Int
    private var undoStack: [PreviewDocument] = []
    private var redoStack: [PreviewDocument] = []

    public init() {
        current = .sample
        capacity = 64
    }

    public init(initial: PreviewDocument, capacity: Int = 64) throws {
        try initial.validate()
        current = initial
        self.capacity = min(max(capacity, 1), 256)
    }

    public var canUndo: Bool { !undoStack.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }

    @discardableResult
    public mutating func apply(_ document: PreviewDocument) throws -> Bool {
        try document.validate()
        guard current != document else { return false }
        undoStack.append(current)
        if undoStack.count > capacity {
            undoStack.removeFirst(undoStack.count - capacity)
        }
        current = document
        redoStack.removeAll()
        return true
    }

    @discardableResult
    public mutating func setStyle(id: String, style: PreviewStyle) throws -> Bool {
        guard let index = current.nodes.firstIndex(where: { $0.id == id }) else {
            throw PreviewError.unknownNode
        }
        var next = current
        next.nodes[index].style = style
        return try apply(next)
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let previous = undoStack.popLast() else { return false }
        redoStack.append(current)
        current = previous
        return true
    }

    @discardableResult
    public mutating func redo() -> Bool {
        guard let next = redoStack.popLast() else { return false }
        undoStack.append(current)
        current = next
        return true
    }
}
