import SwiftUI

extension Font {
    // Sans
    static func instrumentSans(_ size: CGFloat) -> Font {
        .custom("InstrumentSans-Regular", size: size)
    }
    static func instrumentSansMedium(_ size: CGFloat) -> Font {
        .custom("InstrumentSans-Regular_Medium", size: size)
    }
    static func instrumentSansSemiBold(_ size: CGFloat) -> Font {
        .custom("InstrumentSans-Regular_SemiBold", size: size)
    }
    static func instrumentSansBold(_ size: CGFloat) -> Font {
        .custom("InstrumentSans-Regular_Bold", size: size)
    }

    // Sans Italic
    static func instrumentSansItalic(_ size: CGFloat) -> Font {
        .custom("InstrumentSans-Italic", size: size)
    }
    static func instrumentSansMediumItalic(_ size: CGFloat) -> Font {
        .custom("InstrumentSans-Italic_Medium-Italic", size: size)
    }
    static func instrumentSansSemiBoldItalic(_ size: CGFloat) -> Font {
        .custom("InstrumentSans-Italic_SemiBold-Italic", size: size)
    }
    static func instrumentSansBoldItalic(_ size: CGFloat) -> Font {
        .custom("InstrumentSans-Italic_Bold-Italic", size: size)
    }

    // Serif
    static func instrumentSerifItalic(_ size: CGFloat) -> Font {
        .custom("InstrumentSerif-Italic", size: size)
    }
    static func instrumentSerif(_ size: CGFloat) -> Font {
        .custom("InstrumentSerif-Regular", size: size)
    }
}

// MARK: - Instrument Sans styled View extensions
// Applies -2% tracking and 110% line height to all Instrument Sans usage

extension View {
    func instrumentSansFont(_ size: CGFloat) -> some View {
        self.font(.instrumentSans(size))
            .tracking(size * -0.02)
            .lineSpacing(size * 0.1)
    }

    func instrumentSansMediumFont(_ size: CGFloat) -> some View {
        self.font(.instrumentSansMedium(size))
            .tracking(size * -0.02)
            .lineSpacing(size * 0.1)
    }

    func instrumentSansSemiBoldFont(_ size: CGFloat) -> some View {
        self.font(.instrumentSansSemiBold(size))
            .tracking(size * -0.02)
            .lineSpacing(size * 0.1)
    }

    func instrumentSansBoldFont(_ size: CGFloat) -> some View {
        self.font(.instrumentSansBold(size))
            .tracking(size * -0.02)
            .lineSpacing(size * 0.1)
    }

    func instrumentSansItalicFont(_ size: CGFloat) -> some View {
        self.font(.instrumentSansItalic(size))
            .tracking(size * -0.02)
            .lineSpacing(size * 0.1)
    }

    func instrumentSansMediumItalicFont(_ size: CGFloat) -> some View {
        self.font(.instrumentSansMediumItalic(size))
            .tracking(size * -0.02)
            .lineSpacing(size * 0.1)
    }

    func instrumentSansSemiBoldItalicFont(_ size: CGFloat) -> some View {
        self.font(.instrumentSansSemiBoldItalic(size))
            .tracking(size * -0.02)
            .lineSpacing(size * 0.1)
    }

    func instrumentSansBoldItalicFont(_ size: CGFloat) -> some View {
        self.font(.instrumentSansBoldItalic(size))
            .tracking(size * -0.02)
            .lineSpacing(size * 0.1)
    }
}
