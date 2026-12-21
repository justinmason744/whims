//
//  Tab.swift
//  Whims
//
//  Created by Justin Mason on 3/25/26.
//


import SwiftUI

enum Tab: Int {
    case history = 0
    case whims = 1
    case profile = 2
}

struct CustomTabBar: View {
    @Binding var selectedTab: Tab

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.whimNearBlack.opacity(0.12))
                .frame(height: 0.5)

            HStack {
                tabButton(icon: "book", label: "History", tab: .history)
                Spacer()
                tabButton(icon: "house", label: "Home", tab: .whims)
                Spacer()
                tabButton(icon: "face.smiling", label: "Profile", tab: .profile)
            }
            .padding(.horizontal, 40)
            .padding(.top, 8)
            .padding(.bottom, 6)
        }
        .frame(maxWidth: .infinity)
        .background(
            Rectangle()
                .fill(Color.whimGreen)
                .shadow(color: .black.opacity(0.08), radius: 8, y: -2)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func tabButton(icon: String, label: String, tab: Tab) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
                Haptics.light()
            }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if selectedTab == tab {
                        Circle()
                            .fill(.white)
                            .frame(width: 44, height: 44)
                    }
                    Image(systemName: selectedTab == tab ? "\(icon).fill" : icon)
                        .font(.system(size: 20))
                        .foregroundStyle(selectedTab == tab ? Color.whimGreen : .white.opacity(0.6))
                }
                .frame(height: 44)

                Text(label)
                    .instrumentSansFont(10)
                    .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.72))
            }
            .scaleEffect(selectedTab == tab ? 1.05 : 1.0)
        }
        .buttonStyle(.plain)
    }
}
