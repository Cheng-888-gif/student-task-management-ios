import SwiftUI

/// First analysis page — weekly summary with a donut & task category list.
/// Top-right pills navigate to Time Analysis / Skill Tree / Honour.
struct WeeklySummaryView: View {
    @EnvironmentObject var store: AppStore
    @State private var goTime = false
    @State private var goSkill = false
    @State private var goHonour = false
    @State private var expanded: Set<TaskCategory> = []

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack(alignment: .top) {
                            Text("Weekly\nsummary")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundStyle(Palette.title)
                                .lineSpacing(2)
                            Spacer()
                            VStack(spacing: 8) {
                                BluePill(title: "Time Analysis") { goTime = true }
                                BluePill(title: "Skill Tree")   { goSkill = true }
                                BluePill(title: "Honour")       { goHonour = true }
                            }.frame(width: 160)
                        }
                        .padding(.top, 8)

                        donutCard.padding(.top, 2)

                        Text("Tasks Category")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Palette.title)
                            .padding(.top, 6)

                        VStack(spacing: 12) {
                            ForEach(categoriesForDisplay, id: \.0) { (cat, ratio) in
                                CategoryRow(category: cat,
                                            progressText: progressText(cat),
                                            expanded: expanded.contains(cat)) {
                                    withAnimation {
                                        if expanded.contains(cat) { expanded.remove(cat) } else { expanded.insert(cat) }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 130)
                }
            }
            .navigationDestination(isPresented: $goTime) {
                TimeAnalysisView().environmentObject(store)
            }
            .navigationDestination(isPresented: $goSkill) {
                SkillTreeView().environmentObject(store)
            }
            .navigationDestination(isPresented: $goHonour) {
                HonourView().environmentObject(store)
            }
        }
    }

    private var donutCard: some View {
        CardContainer(padding: 16) {
            HStack {
                Spacer()
                ZStack {
                    DonutChart(slices: weeklySlices, thickness: 28,
                               emptyColor: Color(hex: 0xDCDDEC))
                    VStack(spacing: 0) {
                        Text("Total Tasks").font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Palette.subtitle)
                        Text("Completed:").font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Palette.subtitle)
                        Text("\(Int(overallCompletionRatio * 100))").font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Palette.title)
                        Text("%").font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Palette.title)
                    }
                }
                .frame(width: 220, height: 220)
                Spacer()
            }
        }
    }

    private var weeklySlices: [DonutSlice] {
        let cats = store.weeklyCategoryCounts()
        return cats.map { DonutSlice(value: Double($0.1), color: $0.0.tint, label: $0.0.rawValue) }
    }

    private var overallCompletionRatio: Double {
        let done = store.tasks.filter { $0.status == .completed }.count
        let total = max(store.tasks.count, 1)
        return Double(done) / Double(total)
    }

    private var categoriesForDisplay: [(TaskCategory, Double)] {
        store.weeklyCategoryCounts().map { ($0.0, Double($0.1)) }
    }

    private func progressText(_ c: TaskCategory) -> String {
        let relevant = store.tasks.filter { $0.category == c }
        guard !relevant.isEmpty else { return "0 / 0" }
        let done = relevant.filter { $0.status == .completed }.count
        return "\(done) / \(relevant.count)"
    }
}

private struct CategoryRow: View {
    let category: TaskCategory
    let progressText: String
    let expanded: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack {
                Image(systemName: category.iconName)
                    .foregroundStyle(category.tint)
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 40, height: 40)
                    .background(category.softBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                VStack(alignment: .leading, spacing: 2) {
                    Text(category.rawValue).font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Palette.title)
                    Text(progressText).font(.system(size: 12))
                        .foregroundStyle(Palette.subtitle)
                }
                Spacer()
                Image(systemName: expanded ? "chevron.up" : "chevron.right")
                    .foregroundStyle(Palette.subtitle)
            }
            .padding(.horizontal, 14).frame(height: 66)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
    }
}
