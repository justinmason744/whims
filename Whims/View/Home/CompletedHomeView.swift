import SwiftUI

struct CompletedHomeView: View {
    let whim: Whim
    let count: Int
    let userName: String
    var onOpenCompletedWhim: () -> Void

    var body: some View {
        HomeModeLayoutView(
            mode: .completed,
            whim: whim,
            userName: userName,
            peopleCount: count,
            onPrimaryAction: onOpenCompletedWhim,
            onWhimCardTap: onOpenCompletedWhim
        )
    }
}
