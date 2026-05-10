import SwiftUI

struct GradientBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Palette.bgTop, Palette.bgBottom, .white],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

struct PrimaryPillButton: View {
    let title: String
    var icon: String?
    var enabled: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon { Image(systemName: icon) }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .foregroundStyle(.white)
            .background(
                LinearGradient(
                    colors: [Palette.blueStart, Palette.blueEnd],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .opacity(enabled ? 1 : 0.5)
        }
        .disabled(!enabled)
    }
}

struct SecondaryPillButton: View {
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .fontWeight(.semibold)
                .foregroundStyle(Palette.title)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color(hex: 0xE3E4F0))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}

struct CardContainer<Content: View>: View {
    var padding: CGFloat = 16
    var corner: CGFloat = 22
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(padding)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 14, y: 6)
    }
}

struct RoundedBackButton: View {
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.left")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Palette.title)
                .frame(width: 38, height: 38)
                .background(Color.white)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
        }
    }
}

struct BluePill: View {
    let title: String
    var trailing: String? = "chevron.right"
    var action: (() -> Void)? = nil
    var body: some View {
        Button {
            action?()
        } label: {
            HStack {
                Text(title).fontWeight(.semibold).foregroundStyle(.white)
                Spacer(minLength: 8)
                if let trailing { Image(systemName: trailing).foregroundStyle(.white) }
            }
            .padding(.horizontal, 16).padding(.vertical, 10)
            .background(
                LinearGradient(colors: [Palette.blueStart, Palette.blueEnd],
                               startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
