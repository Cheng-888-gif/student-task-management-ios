import SwiftUI

enum AppTab: Int, CaseIterable {
    case home, chat, achieve

    var title: String {
        switch self {
        case .home:    return "HOME"
        case .chat:    return "CHAT"
        case .achieve: return "ACHIEVE"
        }
    }

    var icon: String {
        switch self {
        case .home:    return "house"
        case .chat:    return "bubble.left"
        case .achieve: return "trophy"
        }
    }
}

struct RootTabView: View {
    @EnvironmentObject var store: AppStore
    @State private var tab: AppTab = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .home:    DashboardView()
                case .chat:    ChatHomeView()
                case .achieve: WeeklySummaryView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            CustomTabBar(selected: $tab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

struct CustomTabBar: View {
    @Binding var selected: AppTab

    var body: some View {
        HStack {
            ForEach(AppTab.allCases, id: \.self) { t in
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) { selected = t }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: selected == t ? t.icon + ".fill" : t.icon)
                            .font(.system(size: 20, weight: .semibold))
                        Text(t.title)
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1)
                    }
                    .foregroundStyle(selected == t ? Palette.blueEnd : Palette.subtitle)
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 26)
        .background(
            Color.white
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .shadow(color: .black.opacity(0.06), radius: 16, y: -2)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
