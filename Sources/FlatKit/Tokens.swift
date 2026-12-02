import SwiftUI

public enum Spacing {
    public static let x1: CGFloat = 4
    public static let x2: CGFloat = 8
    public static let x3: CGFloat = 12
    public static let x4: CGFloat = 16
    public static let x5: CGFloat = 20
    public static let x6: CGFloat = 24
    public static let x8: CGFloat = 32
    public static let x10: CGFloat = 40
    public static let x12: CGFloat = 48
}

public enum Radius {
    public static let sm: CGFloat = 8
    public static let md: CGFloat = 12
    public static let lg: CGFloat = 16
    public static let xl: CGFloat = 24
}

public enum TouchTarget {
    #if os(macOS)
    public static let hitRegion: CGFloat = 28
    public static let minimumVisual: CGFloat = 20
    #else
    public static let hitRegion: CGFloat = 44
    public static let minimumVisual: CGFloat = 28
    #endif
}

public extension View {
    func hitRegion() -> some View {
        frame(minWidth: TouchTarget.hitRegion, minHeight: TouchTarget.hitRegion)
            .contentShape(.rect)
    }
}
