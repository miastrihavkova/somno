import SwiftUI

extension Color {
    init(hex: UInt32) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }
}

enum SomnoColor {
    static let background = Color(hex: 0xFBF6F7)
    static let card = Color.white
    static let ink = Color(hex: 0x3A2F3A)
    static let muted = Color(hex: 0x9A8A96)
    static let line = Color(hex: 0xF0E4E8)

    static let alert = Color(hex: 0xEE5D62)
    static let alertSoft = Color(hex: 0xFFE7E8)
    static let ok = Color(hex: 0x38A173)
    static let okSoft = Color(hex: 0xE2F5EA)
    static let aware = Color(hex: 0xC98A1B)
    static let awareSoft = Color(hex: 0xFFF1D6)
    static let over = Color(hex: 0x6B6FD1)
    static let overSoft = Color(hex: 0xEEEFFF)

    static let feeling = Color(hex: 0xF29AB0)
    static let sleepLow = Color(hex: 0xFFD3D6)
    static let sleepOk = Color(hex: 0xC9ECD9)

    static let watchAlert = Color(hex: 0xFF7A7F)
    static let watchOk = Color(hex: 0x7FDCAE)
    static let watchAware = Color(hex: 0xFFCF6B)
    static let watchOver = Color(hex: 0xB3B6FF)
}

extension Font {
    static func somno(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}
