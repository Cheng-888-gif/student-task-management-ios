import SwiftUI

/// Reward honour wall.
struct HonourView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var filter: Achievement.Category? = nil

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    header
                    ForEach(Achievement.Category.allCases, id: \.self) { cat in
                        if filter == nil || filter == cat {
                            categorySection(cat)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 130)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) { RoundedBackButton { dismiss() } }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            Text("Honour")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Palette.title)
            Spacer()
            Menu {
                Button("All") { filter = nil }
                ForEach(Achievement.Category.allCases, id: \.self) { c in
                    Button(c.rawValue) { filter = c }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(filter?.rawValue ?? "Honour List")
                        .fontWeight(.semibold)
                    Image(systemName: "chevron.down")
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 14).frame(height: 34)
                .background(LinearGradient(colors: [Palette.blueStart, Palette.blueEnd],
                                           startPoint: .leading, endPoint: .trailing))
                .clipShape(Capsule())
            }
        }
        .padding(.top, 8)
    }

    @ViewBuilder private func categorySection(_ cat: Achievement.Category) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(cat.rawValue)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14).padding(.vertical, 6)
                    .background(
                        LinearGradient(colors: [Palette.blueStart, Palette.blueEnd],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(Capsule())
                Spacer()
            }
            let items = store.honours.filter { $0.category == cat }
            if items.isEmpty {
                HonourCard(icon: "🔒", text: "No achievement yet. Keep going!")
            } else {
                ForEach(items) { a in
                    HonourCard(icon: a.iconEmoji, text: a.text)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

private struct HonourCard: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(icon).font(.system(size: 22))
            Text(text)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Palette.title)
                .multilineTextAlignment(.leading)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
    }
}
