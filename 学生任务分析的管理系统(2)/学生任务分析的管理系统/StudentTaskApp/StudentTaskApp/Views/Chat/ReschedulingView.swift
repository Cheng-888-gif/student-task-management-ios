import SwiftUI

struct ReschedulingView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var quickInput: String = ""
    @State private var goListen = false
    @State private var pushThreadID: UUID?
    @State private var goConsult = false

    var body: some View {
        ZStack {
            GradientBackground()
            VStack(spacing: 0) {
                Spacer().frame(height: 8)

                Text("Re-scheduling Tasks")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Palette.title)
                    .padding(.top, 6)

                VStack(spacing: 14) {
                    optionRow(icon: "calendar.badge.clock",
                              tint: Color(hex: 0xFF8A4A),
                              title: "Tasks Break-down") {
                        startThread(title: "Break my tasks down",
                                    seedUser: "Please break my current tasks down into smaller steps.")
                    }
                    optionRow(icon: "clock",
                              tint: Color(hex: 0x2AB79E),
                              title: "Change Time Periods") {
                        startThread(title: "Change time periods",
                                    seedUser: "Can you re-balance my time across the next 3 days?")
                    }
                    optionRow(icon: "face.dashed",
                              tint: Color(hex: 0x7B8BFF),
                              title: "Reflect Issues") {
                        startThread(title: "Reflect issues",
                                    seedUser: "I feel stuck and behind schedule, what should I do?")
                    }
                }
                .padding(.top, 24)
                .padding(.horizontal, 20)

                Spacer()

                quickBar.padding(.horizontal, 20).padding(.bottom, 130)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                RoundedBackButton { dismiss() }
            }
        }
        .navigationDestination(isPresented: $goListen) {
            ListeningView().environmentObject(store)
        }
        .navigationDestination(isPresented: $goConsult) {
            if let id = pushThreadID {
                AssignmentConsultationView(threadID: id).environmentObject(store)
            }
        }
    }

    private func startThread(title: String, seedUser: String) {
        let t = store.addThread(title: title)
        store.appendMessage(ChatMessage(role: .user, text: seedUser), to: t.id)
        store.simulateBotReply(to: seedUser, in: t.id)
        pushThreadID = t.id
        goConsult = true
    }

    private func optionRow(icon: String, tint: Color, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .foregroundStyle(tint)
                    .font(.system(size: 16, weight: .semibold))
                    .frame(width: 34, height: 34)
                    .background(tint.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 10))
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Palette.title)
                Spacer()
            }
            .padding(.horizontal, 14).frame(height: 62)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
        }.buttonStyle(.plain)
    }

    private var quickBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Button {
                    if !quickInput.isEmpty {
                        startThread(title: quickInput, seedUser: quickInput)
                        quickInput = ""
                    }
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 30, height: 30)
                        .foregroundStyle(Palette.title)
                        .background(Color(hex: 0xEDEEF5)).clipShape(Circle())
                }.buttonStyle(.plain)
                TextField("Tell me more~", text: $quickInput).font(.system(size: 14))
            }
            .padding(.horizontal, 10).frame(height: 46)
            .background(Color.white).clipShape(Capsule())

            Button { goListen = true } label: {
                Image(systemName: "mic.fill")
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(LinearGradient(colors: [Palette.orange, Palette.orangeDeep], startPoint: .top, endPoint: .bottom))
                    .clipShape(Circle())
                    .shadow(color: Palette.orangeDeep.opacity(0.4), radius: 8, y: 3)
            }.buttonStyle(.plain)
        }
    }
}
