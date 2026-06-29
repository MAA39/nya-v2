import XCTest
@testable import NyaCore

final class FocusStateMapperTests: XCTestCase {
    func testDevToolsReturnZeroLoad() {
        let mapper = FocusStateMapper()
        let load = mapper.petLoad(forBundleID: "com.apple.dt.Xcode", elapsedSeconds: 3600)
        XCTAssertEqual(load, 0.0, accuracy: 0.001)
    }

    func testSNSEscalatesWithTime() {
        let mapper = FocusStateMapper(thresholdSeconds: 600)
        let half = mapper.petLoad(forBundleID: "com.atebits.Tweetie2", elapsedSeconds: 300)
        XCTAssertGreaterThan(half, 0.3)
        XCTAssertLessThan(half, 1.0)
        let full = mapper.petLoad(forBundleID: "com.atebits.Tweetie2", elapsedSeconds: 600)
        XCTAssertEqual(full, 1.0, accuracy: 0.001)
    }

    func testAlertTriggersAtThreshold() {
        let mapper = FocusStateMapper(thresholdSeconds: 900)
        XCTAssertFalse(mapper.shouldAlert(forBundleID: "com.atebits.Tweetie2", elapsedSeconds: 899))
        XCTAssertTrue(mapper.shouldAlert(forBundleID: "com.atebits.Tweetie2", elapsedSeconds: 900))
    }

    func testDevToolsNeverAlert() {
        let mapper = FocusStateMapper(thresholdSeconds: 60)
        XCTAssertFalse(mapper.shouldAlert(forBundleID: "com.apple.dt.Xcode", elapsedSeconds: 99999))
    }

    func testUnknownAppIsNeutral() {
        XCTAssertEqual(FocusStateMapper.category(forBundleID: "com.unknown.app"), .neutral)
    }
}
