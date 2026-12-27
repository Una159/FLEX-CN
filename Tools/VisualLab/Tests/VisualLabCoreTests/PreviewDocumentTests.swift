import Foundation
import XCTest
@testable import VisualLabCore

final class PreviewDocumentTests: XCTestCase {
    func testSampleRoundTrip() throws {
        let sample = PreviewDocument.sample
        let encoded = try sample.encoded()
        XCTAssertEqual(try PreviewDocument.decoded(from: encoded), sample)
        XCTAssertEqual(try sample.encoded(), encoded)
    }

    func testRejectUnsupportedVersion() {
        var document = PreviewDocument.sample
        document.version = 999
        XCTAssertThrowsError(try document.validate()) {
            XCTAssertEqual($0 as? PreviewError, .unsupportedVersion(999))
        }
    }

    func testRejectDuplicateIdentifiersAndEmptyDocuments() {
        var document = PreviewDocument.sample
        document.nodes.append(document.nodes[0])
        XCTAssertThrowsError(try document.validate()) {
            XCTAssertEqual($0 as? PreviewError, .duplicateNodeID)
        }
        document.nodes = []
        XCTAssertThrowsError(try document.validate()) {
            XCTAssertEqual($0 as? PreviewError, .invalidNodeCount)
        }
    }

    func testRejectInvalidStyleAndNonfiniteValues() {
        var style = PreviewStyle()
        style.width = 481
        XCTAssertThrowsError(try style.validate()) {
            XCTAssertEqual($0 as? PreviewError, .invalidStyle("width"))
        }
        style.width = .nan
        XCTAssertThrowsError(try style.validate())
    }

    func testRejectOversizeImport() {
        XCTAssertThrowsError(try PreviewDocument.decoded(
            from: Data(repeating: 0, count: PreviewDocument.maximumBytes + 1)
        )) {
            XCTAssertEqual($0 as? PreviewError, .fileTooLarge)
        }
    }
}

final class PreviewHistoryTests: XCTestCase {
    func testUndoRedoAndBranch() throws {
        var history = PreviewHistory()
        let original = history.current
        var style = original.nodes[0].style
        style.width = 300
        try history.setStyle(id: original.nodes[0].id, style: style)
        let edited = history.current
        XCTAssertTrue(history.canUndo)
        XCTAssertFalse(history.canRedo)
        XCTAssertTrue(history.undo())
        XCTAssertEqual(history.current, original)
        XCTAssertTrue(history.redo())
        XCTAssertEqual(history.current, edited)
        XCTAssertTrue(history.undo())
        style.width = 310
        try history.setStyle(id: original.nodes[0].id, style: style)
        XCTAssertFalse(history.canRedo)
    }

    func testBoundedHistoryAndNoOp() throws {
        var history = try PreviewHistory(initial: .sample, capacity: 2)
        let unchanged = history.current
        XCTAssertFalse(try history.apply(unchanged))
        XCTAssertFalse(history.canUndo)
        for width in [290.0, 300.0, 310.0] {
            var style = history.current.nodes[0].style
            style.width = width
            try history.setStyle(id: "heading", style: style)
        }
        XCTAssertTrue(history.undo())
        XCTAssertTrue(history.undo())
        XCTAssertFalse(history.undo())
        XCTAssertEqual(history.current.nodes[0].style.width, 290)
    }

    func testRejectedEditLeavesStateUnchanged() {
        var history = PreviewHistory()
        let original = history.current
        var style = original.nodes[0].style
        style.opacity = -1
        XCTAssertThrowsError(try history.setStyle(id: "heading", style: style))
        XCTAssertThrowsError(try history.setStyle(id: "absent", style: .init()))
        XCTAssertEqual(history.current, original)
        XCTAssertFalse(history.canUndo)
    }
}
