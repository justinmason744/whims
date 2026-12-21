import Testing
import WhimsCore
import WhimsUI

struct PaletteTests {
    @Test(arguments: Kind.allCases)
    func everyKindHasAFiveStopRamp(kind: Kind) {
        #expect(Palette.ramp(for: kind).hexes.count == 5)
    }

    @Test(arguments: FeelingPreset.allCases)
    func everyFeelingHasAFiveStopRamp(feeling: FeelingPreset) {
        #expect(Palette.ramp(for: feeling).hexes.count == 5)
    }

    @Test func kindsAndFeelingsEachHaveTheirOwnPaint() {
        let kinds = Set(Kind.allCases.map(Palette.ramp(for:)))
        let feelings = Set(FeelingPreset.allCases.map(Palette.ramp(for:)))
        #expect(kinds.count == Kind.allCases.count)
        #expect(feelings.count == FeelingPreset.allCases.count)
    }

    @Test func customFeelingBorrowsItsPresetPaint() throws {
        let custom = try #require(CustomFeeling(name: "Wobbly", face: .giddy, paint: .lucky))
        #expect(Palette.ramp(for: .custom(custom)) == Palette.ramp(for: .lucky))
    }

    @Test(arguments: Kind.allCases.map(Palette.ramp(for:)) + [Palette.ground, Palette.hold])
    func rampsRunFromDeepToWash(ramp: Ramp) {
        let lightness = ramp.hexes.map { hex in
            Double((hex >> 16) & 0xFF) + Double((hex >> 8) & 0xFF) + Double(hex & 0xFF)
        }
        #expect(lightness == lightness.sorted())
    }
}
