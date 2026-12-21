import CoreGraphics

/// Corner radii. Corners stay modest: photos and cards use tight radii, not bubbly squircles.
/// Use `RoundedRectangle(cornerRadius:style: .continuous)`.
public enum Radius {
    /// Thumbnails and small photos. 12 pt.
    public static let small: CGFloat = 12
    /// Grouped rows and notes. 18 pt.
    public static let medium: CGFloat = 18
    /// Cards. 20 pt.
    public static let large: CGFloat = 20
    /// Sheets floating above the screen. 44 pt, close to the display corner.
    public static let sheet: CGFloat = 44
}

/// Spacing on a 4 pt grid.
public enum Spacing {
    public static let xxSmall: CGFloat = 4
    public static let xSmall: CGFloat = 8
    public static let small: CGFloat = 12
    public static let medium: CGFloat = 16
    public static let large: CGFloat = 20
    public static let xLarge: CGFloat = 24
    public static let xxLarge: CGFloat = 32
}
