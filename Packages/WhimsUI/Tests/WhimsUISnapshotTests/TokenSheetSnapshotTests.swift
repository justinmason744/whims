#if os(iOS)
import WhimsUI
import XCTest

@MainActor
final class TokenSheetSnapshotTests: XCTestCase {
    func testTokenSheet() {
        assertVariants(of: TokenSheet())
    }
}
#endif
