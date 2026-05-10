import SwiftUI

/// Skill-tree reward screen — a stylised tree whose branches unlock as
/// tasks are completed.
struct SkillTreeView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var expanded = true
    @State private var goHonour = false

    var body: some View {
        ZStack {
            GradientBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        Text("Skill Tree")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(Palette.title)
                        Spacer()
                        BluePill(title: "Honour") { goHonour = true }.frame(width: 150)
                    }
                    .padding(.top, 8)

                    treeCard
                    conclusionCard

                    Button {
                        goHonour = true
                    } label: {
                        HStack { Spacer(); Text("Your Honour").fontWeight(.bold); Spacer() }
                            .foregroundStyle(.white)
                            .frame(height: 52)
                            .background(
                                LinearGradient(colors: [Palette.blueStart, Palette.blueEnd],
                                               startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 140)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) { RoundedBackButton { dismiss() } }
        }
        .navigationDestination(isPresented: $goHonour) {
            HonourView().environmentObject(store)
        }
    }

    private var treeCard: some View {
        CardContainer(padding: 0) {
            VStack(spacing: 0) {
                SkillTreeCanvas(branches: store.skillBranches)
                    .frame(height: 360)
            }
        }
    }

    private var conclusionCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(Color(hex: 0x2AB79E))
                    Text("Personal Conclusion").font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Palette.title)
                    Spacer()
                    Button { withAnimation { expanded.toggle() } } label: {
                        Image(systemName: expanded ? "chevron.up" : "chevron.down")
                            .foregroundStyle(Palette.subtitle)
                    }.buttonStyle(.plain)
                }
                if expanded {
                    HStack {
                        Text("SKILLS TREE").font(.system(size: 11, weight: .semibold)).tracking(1)
                            .foregroundStyle(Palette.subtitle)
                        Spacer()
                        Text("\(Int(store.overallSkillProgress * 100))%")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Palette.blueEnd)
                    }
                    ProgressView(value: store.overallSkillProgress)
                        .tint(Color(hex: 0x2AB79E))
                }
            }
        }
    }
}

/// Simple illustrative skill tree rendered with SwiftUI shapes + emoji icons.
private struct SkillTreeCanvas: View {
    let branches: [SkillBranch]

    var body: some View {
        ZStack {
            // Soil base
            Ellipse()
                .fill(Color(hex: 0x7A4E27))
                .frame(height: 50)
                .offset(y: 150)
            Ellipse()
                .fill(Color(hex: 0x5D3A1E))
                .frame(height: 26)
                .offset(y: 164)

            // Trunk
            Capsule()
                .fill(LinearGradient(colors: [Color(hex: 0x6FBE6E), Color(hex: 0x3E8B52)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 20, height: 170)
                .offset(y: 55)

            // Branches
            ForEach(0..<branches.count, id: \.self) { i in
                branchView(for: branches[i], angle: angle(for: i))
            }

            // Time management crown
            if branches.indices.contains(0) {
                crownLeaf(branches[0])
                    .offset(y: -140)
            }
        }
        .padding(.horizontal, 10)
    }

    private func angle(for i: Int) -> Double {
        // Spread remaining branches to left/right.
        switch i {
        case 1: return -40
        case 2: return 40
        default: return 0
        }
    }

    private func branchView(for branch: SkillBranch, angle: Double) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(branch.progress > 0 ? Color(hex: 0x9ED396) : Color(hex: 0xCFCFCF))
                    .frame(width: 70, height: 70)
                Image(systemName: branchIcon(for: branch.title))
                    .foregroundStyle(.white)
                    .font(.system(size: 22, weight: .bold))
            }
            .overlay(
                Text(branch.title)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Color(hex: 0x4F8F3E).opacity(0.85))
                    .clipShape(Capsule())
                    .offset(y: 38)
            )

            VStack(spacing: 4) {
                ForEach(branch.leaves) { leaf in
                    leafPill(leaf)
                }
            }
            .padding(.top, 30)
        }
        .offset(x: CGFloat(angle) * 2.2, y: angle == 0 ? -60 : -10)
    }

    private func crownLeaf(_ branch: SkillBranch) -> some View {
        ZStack {
            Circle().fill(Color(hex: 0xD2F0CE)).frame(width: 90, height: 90)
            Image(systemName: branchIcon(for: branch.title))
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(Color(hex: 0x3E8B52))
        }
        .overlay(
            Text(branch.title).font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background(Color(hex: 0x4F8F3E).opacity(0.85))
                .clipShape(Capsule())
                .offset(y: 50)
        )
    }

    private func leafPill(_ leaf: SkillLeaf) -> some View {
        HStack(spacing: 4) {
            Image(systemName: leaf.unlocked ? "checkmark.seal.fill" : "lock.fill")
                .font(.system(size: 10))
                .foregroundStyle(leaf.unlocked ? Color(hex: 0x3E8B52) : .white.opacity(0.8))
            Text(leaf.title).font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(leaf.unlocked ? Color(hex: 0x9ED396) : Color(hex: 0xBCBCBC))
        .clipShape(Capsule())
    }

    private func branchIcon(for title: String) -> String {
        switch title {
        case "Time Management": return "clock.fill"
        case "Focus":           return "brain.head.profile"
        case "Prioritisation":  return "target"
        default:                return "leaf.fill"
        }
    }
}
