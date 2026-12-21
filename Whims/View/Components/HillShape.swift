//
//  HillShape.swift
//  Whims
//
//  Created by Justin Mason on 3/25/26.
//


import SwiftUI

struct HillShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.6))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.6),
            control: CGPoint(x: rect.width / 2, y: 0)
        )
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}

// Just the curve arc for stroking (no fill area)
struct HillCurveStroke: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.height * 0.6))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: rect.height * 0.6),
            control: CGPoint(x: rect.width / 2, y: 0)
        )
        return path
    }
}