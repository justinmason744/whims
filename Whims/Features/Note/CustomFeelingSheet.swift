import SwiftUI
import WhimsCore
import WhimsUI

/// Make your own feeling: name it, then pick or draw its face, and choose its paint, line and outline.
/// Every choice changes the character itself, live, so what you see is what friends see.
struct CustomFeelingSheet: View {
    let kind: Kind
    let onDone: (CustomFeeling) -> Void

    private enum Part: String, CaseIterable, Identifiable {
        case face = "Face", paint = "Paint", line = "Line", shape = "Shape"
        var id: Self { self }
    }

    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var part: Part = .face
    @State private var expression: WhimsUI.Expression? = .giddy
    @State private var strokes: [[FacePoint]] = []
    @State private var stroke: [FacePoint] = []
    @State private var paint = FeelingColor(Color(red: 0.98, green: 0.62, blue: 0.36))
    @State private var line = FeelingColor(Palette.ink)
    @State private var outline: Kind
    @FocusState private var nameFocused: Bool

    init(kind: Kind, onDone: @escaping (CustomFeeling) -> Void) {
        self.kind = kind
        self.onDone = onDone
        _outline = State(initialValue: kind)
    }

    private var drawing: Bool { expression == nil }

    private var look: FeelingLook {
        let allStrokes = stroke.count > 1 ? strokes + [stroke] : strokes
        return FeelingLook(
            face: expression.map { .expression($0.rawValue) } ?? .drawn(allStrokes),
            paint: paint,
            line: line,
            outline: outline == kind ? nil : outline
        )
    }

    private var feeling: CustomFeeling? {
        CustomFeeling(name: name, face: closestFace, paint: closestPaint, look: look)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.large) {
                    preview
                    TextField("Name it", text: $name)
                        .whimsType(.title2)
                        .multilineTextAlignment(.center)
                        .focused($nameFocused)
                        .submitLabel(.done)
                        .padding(.vertical, 10)
                        .padding(.horizontal, Spacing.large)
                        .background(Palette.ink.opacity(0.05), in: Capsule())
                        .frame(maxWidth: 260)
                    Picker("Part", selection: $part) {
                        ForEach(Part.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Group {
                        switch part {
                        case .face: faces
                        case .paint: paints
                        case .line: lines
                        case .shape: shapes
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity)
                }
                .padding(.horizontal, Spacing.medium)
                .padding(.bottom, Spacing.xLarge)
                .foregroundStyle(Palette.ink)
                .animation(.easeInOut(duration: 0.2), value: part)
            }
            .scrollDisabled(drawing && part == .face)
            .background(Ground())
            .navigationTitle("Your own feeling")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") {
                        if let feeling {
                            onDone(feeling)
                            dismiss()
                        }
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Palette.ink)
                    .foregroundStyle(.white)
                    .disabled(feeling == nil)
                }
            }
        }
        .presentationDetents([.large])
        .sensoryFeedback(.selection, trigger: expression)
        .sensoryFeedback(.selection, trigger: outline)
        .sensoryFeedback(.impact(weight: .light), trigger: strokes.count)
    }

    // MARK: Preview

    private var previewSpec: CharacterSpec {
        let draft = CustomFeeling(name: "draft", face: closestFace, paint: closestPaint, look: look)
        return CharacterSpec(kind: kind, mood: .done, wearing: .custom(draft!))
    }

    /// The character, big. While drawing, touches on it draw the face with a pen as thick as its line.
    private var preview: some View {
        GeometryReader { proxy in
            let frame = FaceFrame(body: BodyShape(outline), in: proxy.size)
            ZStack {
                CharacterView(spec: previewSpec, boils: !drawing || stroke.isEmpty)
                if drawing, strokes.isEmpty, stroke.isEmpty {
                    Circle()
                        .fill(Palette.ink.opacity(0.06))
                        .frame(width: frame.span * 0.8, height: frame.span * 0.8)
                        .position(frame.anchor)
                        .allowsHitTesting(false)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard drawing else { return }
                        stroke.append(frame.facePoint(value.location))
                    }
                    .onEnded { _ in
                        guard drawing else { return }
                        if stroke.count > 1 { strokes.append(stroke) }
                        stroke = []
                    },
                isEnabled: drawing && part == .face
            )
        }
        .frame(height: 250)
        .overlay(alignment: .bottomTrailing) {
            if drawing, !strokes.isEmpty {
                HStack(spacing: 8) {
                    Button("Undo", systemImage: "arrow.uturn.backward") { strokes.removeLast() }
                    Button("Clear", systemImage: "trash") { strokes.removeAll() }
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Your feeling's character")
    }

    // MARK: Parts

    private var faces: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 5), spacing: 10) {
            ForEach(WhimsUI.Expression.allCases, id: \.self) { face in
                choiceTile(selected: expression == face, label: face.rawValue.capitalized + " face") {
                    expression = face
                } content: {
                    CharacterView(
                        spec: CharacterSpec(
                            body: BodyShape(outline),
                            face: .expression(face),
                            mood: .done,
                            paint: Ramp(paint),
                            line: Color(line)
                        ),
                        boils: false
                    )
                }
            }
            choiceTile(selected: drawing, label: "Draw your own face") {
                expression = nil
                nameFocused = false
            } content: {
                Image(systemName: "pencil.and.scribble")
                    .font(.system(size: 22))
                    .accessibilityHidden(true)
            }
        }
    }

    private static let paintChoices: [Color] = [
        Color(red: 0.98, green: 0.62, blue: 0.36), Color(red: 0.97, green: 0.45, blue: 0.55),
        Color(red: 0.93, green: 0.36, blue: 0.36), Color(red: 0.99, green: 0.80, blue: 0.33),
        Color(red: 0.55, green: 0.80, blue: 0.45), Color(red: 0.33, green: 0.74, blue: 0.66),
        Color(red: 0.42, green: 0.66, blue: 0.95), Color(red: 0.45, green: 0.47, blue: 0.90),
        Color(red: 0.70, green: 0.50, blue: 0.92), Color(red: 0.86, green: 0.55, blue: 0.80),
        Color(red: 0.62, green: 0.48, blue: 0.38), Color(red: 0.62, green: 0.65, blue: 0.70)
    ]

    private var paints: some View {
        swatches(Self.paintChoices, selection: $paint) { color in
            PaintDab(ramp: Ramp(FeelingColor(color)))
        }
    }

    private static let lineChoices: [Color] = [
        Palette.ink, Color(red: 0.16, green: 0.22, blue: 0.42), Color(red: 0.36, green: 0.22, blue: 0.16),
        Color(red: 0.40, green: 0.16, blue: 0.36), Color(red: 0.12, green: 0.34, blue: 0.24), Color(red: 0.62, green: 0.14, blue: 0.18)
    ]

    private var lines: some View {
        swatches(Self.lineChoices, selection: $line) { color in
            WobblyCircle(seed: 2, wobble: 0.06)
                .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: 30, height: 30)
        }
    }

    private var shapes: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 5), spacing: 10) {
            ForEach(Kind.allCases, id: \.self) { shape in
                choiceTile(selected: outline == shape, label: BodyShape(shape).rawValue.capitalized + " outline") {
                    outline = shape
                } content: {
                    CharacterView(
                        spec: CharacterSpec(body: BodyShape(shape), face: .own, mood: .done, paint: nil, line: Color(line)),
                        boils: false
                    )
                }
            }
        }
    }

    // MARK: Pieces

    private func choiceTile(
        selected: Bool,
        label: String,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> some View
    ) -> some View {
        Button(action: action) {
            content()
                .frame(height: 58)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
                .background(
                    selected ? Color.white : Palette.ink.opacity(0.035),
                    in: RoundedRectangle(cornerRadius: Radius.medium, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.medium, style: .continuous)
                        .strokeBorder(Palette.ink.opacity(selected ? 0.85 : 0), lineWidth: 1.5)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func swatches(
        _ colors: [Color],
        selection: Binding<FeelingColor>,
        @ViewBuilder swatch: @escaping (Color) -> some View
    ) -> some View {
        let selected = selection.wrappedValue
        let custom = Binding<Color>(get: { Color(selection.wrappedValue) }, set: { selection.wrappedValue = FeelingColor($0) })
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 6), spacing: 12) {
            ForEach(Array(colors.enumerated()), id: \.offset) { _, color in
                let value = FeelingColor(color)
                Button { selection.wrappedValue = value } label: {
                    swatch(color)
                        .frame(width: 46, height: 46)
                        .overlay {
                            if value == selected {
                                WobblyCircle(seed: 1).stroke(Palette.ink, lineWidth: 2).frame(width: 46, height: 46)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(value == selected ? .isSelected : [])
            }
            ColorPicker("Any color", selection: custom, supportsOpacity: false)
                .labelsHidden()
                .frame(width: 46, height: 46)
        }
    }

    // MARK: Closest presets, for places that only show presets

    private var closestFace: FeelingPreset {
        guard let expression, let preset = FeelingPreset(rawValue: expression.rawValue) else { return .giddy }
        return preset
    }

    private var closestPaint: FeelingPreset {
        FeelingPreset.allCases.min { distance($0) < distance($1) } ?? .lucky
    }

    private func distance(_ preset: FeelingPreset) -> Double {
        let other = FeelingColor(Palette.ramp(for: preset).strong)
        return pow(other.red - paint.red, 2) + pow(other.green - paint.green, 2) + pow(other.blue - paint.blue, 2)
    }
}

/// A soft watercolor dab: off-register layers with a darker rim. Never a glossy sphere.
private struct PaintDab: View {
    let ramp: Ramp

    var body: some View {
        ZStack {
            WobblyCircle(seed: 3, wobble: 0.07).fill(ramp.mid).frame(width: 34, height: 34)
            WobblyCircle(seed: 5, wobble: 0.09).fill(ramp.strong.opacity(0.55)).frame(width: 30, height: 28).offset(x: 2, y: -1)
            WobblyCircle(seed: 4, wobble: 0.07).stroke(ramp.deep.opacity(0.35), lineWidth: 1.5).frame(width: 34, height: 34)
        }
    }
}
