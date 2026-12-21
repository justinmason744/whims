//
//  PillStyle.swift
//  Whims
//
//  Created by Justin Mason on 3/25/26.
//


import SwiftUI

enum PillStyle {
    case primary
    case secondary
    case destructive
}

struct PillButton: View {
    let title: String
    var style: PillStyle = .primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .instrumentSansMediumFont(16)
                .foregroundStyle(foregroundColor)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .frame(maxWidth: style == .destructive ? .infinity : nil)
                .background(
                    Capsule()
                        .fill(fillColor)
                )
                .overlay(
                    Capsule()
                        .stroke(strokeColor, lineWidth: style == .secondary ? 1.5 : 0)
                )
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary: return .white
        case .secondary: return .whimNearBlack
        case .destructive: return .red
        }
    }

    private var fillColor: Color {
        switch style {
        case .primary: return .whimNearBlack
        case .secondary: return .clear
        case .destructive: return .clear
        }
    }

    private var strokeColor: Color {
        switch style {
        case .primary: return .clear
        case .secondary: return .whimNearBlack
        case .destructive: return .red.opacity(0.3)
        }
    }
}