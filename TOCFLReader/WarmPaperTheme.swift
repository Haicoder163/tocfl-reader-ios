import SwiftUI
import UIKit

enum WarmPaperPalette: String, CaseIterable, Identifiable {
    case cobalt
    case jade
    case vermilion

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cobalt: return "Thanh lam"
        case .jade: return "Ngọc trà"
        case .vermilion: return "Đèn lồng"
        }
    }

    var subtitle: String {
        switch self {
        case .cobalt: return "Thanh lam · phố đêm"
        case .jade: return "Ngọc trà · núi xanh"
        case .vermilion: return "Đèn lồng · phố cổ"
        }
    }

    var icon: String {
        switch self {
        case .cobalt: return "moon.stars.fill"
        case .jade: return "leaf.fill"
        case .vermilion: return "lightbulb.fill"
        }
    }

    var accent: Color {
        switch self {
        case .cobalt: return Color(red: 157.0 / 255, green: 185.0 / 255, blue: 234.0 / 255)
        case .jade: return Color(red: 152.0 / 255, green: 207.0 / 255, blue: 181.0 / 255)
        case .vermilion: return Color(red: 235.0 / 255, green: 146.0 / 255, blue: 116.0 / 255)
        }
    }

    var accentSoft: Color {
        accent.opacity(0.13)
    }

    var accentInk: Color {
        switch self {
        case .cobalt: return Color(red: 10.0 / 255, green: 15.0 / 255, blue: 30.0 / 255)
        case .jade: return Color(red: 6.0 / 255, green: 19.0 / 255, blue: 15.0 / 255)
        case .vermilion: return Color(red: 26.0 / 255, green: 12.0 / 255, blue: 9.0 / 255)
        }
    }

    var heroGradient: [Color] {
        switch self {
        case .cobalt:
            return [
                Color(red: 13.0 / 255, green: 24.0 / 255, blue: 52.0 / 255),
                Color(red: 48.0 / 255, green: 66.0 / 255, blue: 108.0 / 255)
            ]
        case .jade:
            return [
                Color(red: 11.0 / 255, green: 36.0 / 255, blue: 34.0 / 255),
                Color(red: 37.0 / 255, green: 75.0 / 255, blue: 65.0 / 255)
            ]
        case .vermilion:
            return [
                Color(red: 48.0 / 255, green: 22.0 / 255, blue: 27.0 / 255),
                Color(red: 105.0 / 255, green: 47.0 / 255, blue: 43.0 / 255)
            ]
        }
    }
}

enum WarmPaperTheme {
    static let selectionKey = "tocfl.colorTheme"
    static var palette: WarmPaperPalette {
        WarmPaperPalette(rawValue: UserDefaults.standard.string(forKey: selectionKey) ?? "") ?? .cobalt
    }

    static let canvas = Color(red: 13.0 / 255, green: 14.0 / 255, blue: 17.0 / 255)
    static let card = Color(red: 22.0 / 255, green: 23.0 / 255, blue: 28.0 / 255)
    static let secondaryCard = Color(red: 30.0 / 255, green: 32.0 / 255, blue: 38.0 / 255)
    static let border = Color(red: 39.0 / 255, green: 42.0 / 255, blue: 49.0 / 255)
    static let ink = Color(red: 236.0 / 255, green: 232.0 / 255, blue: 223.0 / 255)
    static let muted = Color(red: 155.0 / 255, green: 152.0 / 255, blue: 143.0 / 255)
    static let faint = Color(red: 109.0 / 255, green: 107.0 / 255, blue: 102.0 / 255)
    static var accent: Color { palette.accent }
    static var accentSoft: Color { palette.accentSoft }
    static var accentInk: Color { palette.accentInk }
    static var heroGradient: [Color] { palette.heroGradient }
    static let success = Color(red: 97.0 / 255, green: 190.0 / 255, blue: 145.0 / 255)
    static let successSoft = Color(red: 97.0 / 255, green: 190.0 / 255, blue: 145.0 / 255).opacity(0.13)
    static let attention = Color(red: 232.0 / 255, green: 169.0 / 255, blue: 94.0 / 255)
    static let attentionSoft = Color(red: 232.0 / 255, green: 169.0 / 255, blue: 94.0 / 255).opacity(0.13)

    static func titleFont(size: CGFloat = 20) -> Font {
        .custom("Fraunces-9ptBlack", size: size, relativeTo: .title).weight(.bold)
    }

    static func bodyFont(size: CGFloat = 15) -> Font {
        .custom("PlusJakartaSans-Regular", size: size, relativeTo: .body)
    }

    static func chineseFont(size: CGFloat = 28) -> Font {
        .custom("NotoSerifSC-ExtraLight", size: size, relativeTo: .body).weight(.semibold)
    }

    static func configureNavigationAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(canvas)
        appearance.titleTextAttributes = [
            .font: UIFont(name: "Fraunces-9ptBlack", size: 20) ?? .boldSystemFont(ofSize: 20),
            .foregroundColor: UIColor(ink)
        ]
        appearance.largeTitleTextAttributes = appearance.titleTextAttributes
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }
}

struct WarmCardStyle: ViewModifier {
    var radius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .background(WarmPaperTheme.card, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(WarmPaperTheme.border, lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.16), radius: 14, y: 5)
    }
}

extension View {
    func warmCard(radius: CGFloat = 20) -> some View {
        modifier(WarmCardStyle(radius: radius))
    }
}
