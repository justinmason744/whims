//
//  ActivityTicker.swift
//  Whims
//
//  Created by Justin Mason on 3/25/26.
//

import SwiftUI
import Combine

struct ActivityTicker: View {
    let baseCount: Int
    @State private var count: Int = 0
    let timer = Timer.publish(every: 3, on: .main, in: .common).autoconnect()

    var body: some View {
        Text("\(count)")
            .instrumentSansMediumFont(16)
            .contentTransition(.numericText())
            .onAppear {
                count = baseCount
            }
            .onReceive(timer) { _ in
                withAnimation(.snappy) {
                    count = baseCount + Int.random(in: -5...5)
                }
            }
    }
}
