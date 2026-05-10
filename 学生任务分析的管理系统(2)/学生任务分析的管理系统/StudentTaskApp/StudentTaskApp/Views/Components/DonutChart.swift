import SwiftUI

struct DonutSlice: Identifiable, Hashable {
    let id = UUID()
    let value: Double
    let color: Color
    let label: String
}

struct DonutChart: View {
    let slices: [DonutSlice]
    var thickness: CGFloat = 28
    var emptyColor: Color = Color(hex: 0xE3E4F0)

    var total: Double { max(slices.reduce(0) { $0 + $1.value }, 0.0001) }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                Circle()
                    .stroke(emptyColor, lineWidth: thickness)

                let normalized = slices.map { $0.value / total }
                ForEach(Array(normalized.enumerated()), id: \.offset) { idx, fraction in
                    let start = normalized.prefix(idx).reduce(0, +)
                    let end = start + fraction
                    Circle()
                        .trim(from: start, to: end)
                        .stroke(slices[idx].color,
                                style: StrokeStyle(lineWidth: thickness, lineCap: .butt))
                        .rotationEffect(.degrees(-90))
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

/// A horizontal colored "bar" used on the time analysis screen.
struct TimeGradientBar: View {
    let colors: [Color]
    var icon: String? = nil

    var body: some View {
        HStack {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.95))
                    .padding(.leading, 12)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.white.opacity(0.9))
                .padding(.trailing, 12)
        }
        .frame(height: 46)
        .background(
            LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
