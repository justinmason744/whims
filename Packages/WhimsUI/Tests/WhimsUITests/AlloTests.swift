import CoreText
import Testing
import WhimsUI

struct AlloTests {
    @Test func registersBundledFonts() {
        #expect(Allo.register())
    }

    @Test(arguments: Allo.Weight.allCases)
    func fontResolvesByPostScriptName(weight: Allo.Weight) {
        Allo.register()
        for name in [weight.postScriptName, weight.displayName] {
            let font = CTFontCreateWithName(name as CFString, 17, nil)
            #expect(CTFontCopyPostScriptName(font) as String == name)
        }
    }
}
