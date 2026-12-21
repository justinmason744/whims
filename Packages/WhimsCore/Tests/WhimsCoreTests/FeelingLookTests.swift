import Foundation
import Testing
@testable import WhimsCore

struct FeelingLookTests {
    @Test func olderCustomFeelingsWithoutALookStillDecode() throws {
        let json = Data(#"{"name":"cozy","face":"giddy","paint":"lucky"}"#.utf8)
        let feeling = try JSONDecoder().decode(CustomFeeling.self, from: json)
        #expect(feeling.name == "cozy")
        #expect(feeling.look == FeelingLook())
    }

    @Test func aDrawnFaceAndColorsRoundTrip() throws {
        let look = FeelingLook(
            face: .drawn([[FacePoint(x: -0.2, y: 0), FacePoint(x: 0.2, y: 0.1)]]),
            paint: FeelingColor(red: 0.2, green: 0.6, blue: 0.9),
            line: FeelingColor(red: 0.1, green: 0.1, blue: 0.3),
            outline: .wander
        )
        let feeling = try #require(CustomFeeling(name: "sunny", face: .giddy, paint: .lucky, look: look))
        let decoded = try JSONDecoder().decode(CustomFeeling.self, from: JSONEncoder().encode(feeling))
        #expect(decoded == feeling)
    }

    @Test func colorsClampToTheValidRange() {
        let color = FeelingColor(red: 1.4, green: -0.2, blue: 0.5)
        #expect(color.red == 1)
        #expect(color.green == 0)
    }
}
