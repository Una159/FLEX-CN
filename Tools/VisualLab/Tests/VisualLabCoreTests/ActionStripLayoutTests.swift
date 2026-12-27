import XCTest
@testable import VisualLabCore

final class ActionStripLayoutTests: XCTestCase {
    func testOrdinaryItemHasSixActions() {
        let layout = ActionStripLayout(supportsDownload: false)
        XCTAssertEqual(layout.visible, [.comment, .reshare, .favorite, .statistics, .save, .share])
        XCTAssertEqual(layout.minimumWidth, 264)
    }

    func testDownloadIsBetweenSaveAndShareWhenSupported() {
        let layout = ActionStripLayout(supportsDownload: true)
        XCTAssertEqual(layout.visible, [.comment, .reshare, .favorite, .statistics, .save, .download, .share])
        XCTAssertEqual(layout.minimumWidth, 308)
    }

    func testEveryVisibilityCombinationPreservesOrderAndEligibility() {
        let actions = PreviewAction.allCases
        for supportsDownload in [false, true] {
            for mask in 0..<(1 << actions.count) {
                let hidden = Set<PreviewAction>(actions.enumerated().compactMap { index, action in
                    mask & (1 << index) != 0 ? action : nil
                })
                let layout = ActionStripLayout(supportsDownload: supportsDownload, hidden: hidden)
                let expected = actions.filter {
                    !hidden.contains($0) && ($0 != .download || supportsDownload)
                }
                XCTAssertEqual(layout.visible, expected)
                XCTAssertEqual(Set(layout.visible).count, layout.visible.count)
                XCTAssertEqual(layout.minimumWidth, Double(expected.count) * 44)
            }
        }
    }

    func testReconfigurationDoesNotKeepOldHiddenState() {
        var layout = ActionStripLayout(supportsDownload: true, hidden: [.favorite, .share])
        XCTAssertFalse(layout.visible.contains(.share))
        layout = ActionStripLayout(supportsDownload: false)
        XCTAssertTrue(layout.visible.contains(.favorite))
        XCTAssertTrue(layout.visible.contains(.share))
        XCTAssertFalse(layout.visible.contains(.download))
    }
}
