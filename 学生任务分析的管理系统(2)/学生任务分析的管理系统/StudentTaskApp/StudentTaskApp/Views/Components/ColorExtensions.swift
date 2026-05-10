import SwiftUI

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xff) / 255.0
        let g = Double((hex >> 8) & 0xff) / 255.0
        let b = Double(hex & 0xff) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

enum Palette {
    // Lavender / purple app background.
    static let bgTop      = Color(hex: 0xDCD8F7)
    static let bgBottom   = Color(hex: 0xEFECFF)

    // Primary blue gradient used on buttons / pills.
    static let blueStart  = Color(hex: 0x5B86F5)
    static let blueEnd    = Color(hex: 0x3A66E8)

    // Teal task card (in-progress card on Dashboard).
    static let tealStart  = Color(hex: 0x22C5C0)
    static let tealEnd    = Color(hex: 0x2AB79E)

    // Orange accents (mic button, session pill).
    static let orange     = Color(hex: 0xFFA36B)
    static let orangeDeep = Color(hex: 0xFF8A4A)

    // Grey text.
    static let title      = Color(hex: 0x1B2340)
    static let subtitle   = Color(hex: 0x6E7599)

    static let cardBG     = Color.white
}
