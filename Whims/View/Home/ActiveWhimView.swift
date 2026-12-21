import SwiftUI

/// Compatibility wrapper kept to avoid breaking older call sites.
/// Home layout is now unified in `HomeModeLayoutView`.
struct ActiveWhimView: View {
    let whim: Whim
    let count: Int
    let userName: String
    var showButtons: Bool = true
    var onDone: () -> Void
    var onPass: () -> Void
    var onCompletedWhimTap: (() -> Void)? = nil

    var body: some View {
        HomeModeLayoutView(
            mode: showButtons ? .active : .completed,
            whim: whim,
            userName: userName,
            peopleCount: count,
            onPrimaryAction: showButtons ? onDone : { onCompletedWhimTap?() },
            onSecondaryAction: showButtons ? onPass : nil,
            onWhimCardTap: onCompletedWhimTap
        )
    }
}
