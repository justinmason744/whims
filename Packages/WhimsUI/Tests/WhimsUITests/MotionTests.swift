import SwiftUI
import Testing
import WhimsUI

struct MotionTests {
    @Test func coversTheBoardsMotionTable() {
        let families = Set(Motion.all.map { $0.name.split(separator: ".").prefix(2).joined(separator: ".") })
        #expect(families == ["swap.word", "come.alive", "hold.fill", "hold.bloom", "hold.spring", "hold.settle"])
    }

    @Test func namesAreUnique() {
        #expect(Set(Motion.all.map(\.name)).count == Motion.all.count)
    }

    @Test(arguments: Motion.all)
    func reduceMotionNeverTravels(motion: Motion) {
        #expect(motion.travel(reduceMotion: true) == 0)
        #expect(motion.travel(reduceMotion: false) == motion.travel)
    }

    @Test(arguments: Motion.all.filter { $0 != .holdFill })
    func reduceMotionVariantIsAShortEase(motion: Motion) {
        #expect(motion.reduced != motion.standard)
        #expect(motion.animation(reduceMotion: true) == motion.reduced)
        #expect(motion.animation(reduceMotion: false) == motion.standard)
    }

    @Test func holdFillKeepsItsPaceWithReduceMotion() {
        #expect(Motion.holdFill.duration == 1.2)
        #expect(Motion.holdFill.reduced == Animation.timingCurve(0.45, 0, 0.2, 1, duration: 1.2))
    }

    @Test func comeAliveTakesAboutASecond() {
        let end = [Motion.comeAlivePaint, .comeAliveOutline, .comeAliveFace, .comeAliveLimbs]
            .map { $0.delay + $0.duration }.max() ?? 0
        #expect(abs(end - 1.1) < 0.001)
    }
}
