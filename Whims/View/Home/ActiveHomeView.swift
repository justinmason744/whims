import SwiftUI

struct ActiveHomeView: View {
    let whim: Whim
    let count: Int
    let userName: String
    var onDone: () -> Void
    var onPass: () -> Void

    var body: some View {
        HomeModeLayoutView(
            mode: .active,
            whim: whim,
            userName: userName,
            peopleCount: count,
            onPrimaryAction: onDone,
            onSecondaryAction: onPass
        )
    }
}
