import SwiftUI

struct TimeAnalysisView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var goSkill = false
    @State private var goHonour = false

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top) {
                        Text("Time Analysis")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Palette.title)
                        Spacer()
                        VStack(spacing: 8) {
                            BluePill(title: "Skill Tree") { goSkill = true }
                            BluePill(title: "Honour")    { goHonour = true }
                        }.frame(width: 150)
                    }
                    .padding(.top, 8)

                    donutCard.padding(.top, 4)

                    Text("Time Breakdown").font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Palette.title)
                        .padding(.top, 6)

                    ForEach(breakdown, id: \.0) { (cat, mins) in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(cat.rawValue)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Palette.title)
                                Text(formatMinutes(mins))
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(cat.tint)
                            }
                            TimeGradientBar(
                                colors: gradientColors(for: cat),
                                icon: cat.iconName
                            )
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 130)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                RoundedBackButton { dismiss() }
            }
        }
        .navigationDestination(isPresented: $goSkill) {
            SkillTreeView().environmentObject(store)
        }
        .navigationDestination(isPresented: $goHonour) {
            HonourView().environmentObject(store)
        }
    }

    private var totalMinutes: Int { breakdown.reduce(0) { $0 + $1.1 } }

    private var donutCard: some View {
        CardContainer(padding: 16) {
            HStack {
                Spacer()
                ZStack {
                    DonutChart(slices: breakdown.map {
                        DonutSlice(value: Double($0.1), color: $0.0.tint, label: $0.0.rawValue)
                    }, thickness: 30, emptyColor: Color(hex: 0xEAEBF5))
                    VStack(spacing: 2) {
                        Text("Total Tasks").font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Palette.subtitle)
                        Text("Spent Time:").font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Palette.subtitle)
                        Text(formatTotal(totalMinutes)).font(.system(size: 26, weight: .bold))
                            .foregroundStyle(Palette.title)
                    }
                }
                .frame(width: 230, height: 230)
                Spacer()
            }
        }
    }

    private var breakdown: [(TaskCategory, Int)] {
        let raw = store.timeBreakdown().filter { $0.1 > 0 }
        return raw.isEmpty ? fallback : raw
    }

    private var fallback: [(TaskCategory, Int)] {
        [(.essay, 195), (.caseStudy, 135), (.programming, 100), (.interviewReport, 40)]
    }

    private func formatMinutes(_ m: Int) -> String {
        let h = m / 60
        let mm = m % 60
        if h == 0 { return "\(mm)m" }
        if mm == 0 { return "\(h)h" }
        return "\(h)h\(mm)m"
    }

    private func formatTotal(_ m: Int) -> String {
        let h = m / 60
        let mm = m % 60
        return "\(h)h\(mm)m"
    }

    private func gradientColors(for c: TaskCategory) -> [Color] {
        switch c {
        case .essay:            return [Color(hex: 0xFFD3B8), Color(hex: 0xFF9F6B)]
        case .interviewVideo:   return [Color(hex: 0xFFB19A), Color(hex: 0xFF7A59)]
        case .caseStudy:        return [Color(hex: 0xA3C6FF), Color(hex: 0x5E7BFB)]
        case .programming:      return [Color(hex: 0xE08BFF), Color(hex: 0x6A63FF)]
        case .interviewReport:  return [Color(hex: 0xA5EEC8), Color(hex: 0x2AB79E)]
        case .mainReport:       return [Color(hex: 0x78F0D0), Color(hex: 0x22C5C0)]
        }
    }
}
