import SwiftUI

struct IdleHomeView: View {
    let whim: Whim
    let peopleCount: Int
    let userName: String
    var onJoin: () -> Void

    var body: some View {
        HomeModeLayoutView(
            mode: .idle,
            whim: whim,
            userName: userName,
            peopleCount: peopleCount,
            onPrimaryAction: onJoin
        )
    }
}
