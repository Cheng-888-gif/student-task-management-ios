import SwiftUI

/// First chat screen — "Hi XXX! How can I help you today?"
struct ChatHomeView: View {
    @EnvironmentObject var store: AppStore
    @State private var showHistory = false
    @State private var goReschedule = false
    @State private var goConsult = false
    @State private var goListen = false
    @State private var quickInput: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                VStack(spacing: 0) {
                    HStack {
                        Button { showHistory.toggle() } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "clock.arrow.circlepath")
                                Text("History").font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundStyle(Palette.title)
                            .padding(.horizontal, 12).padding(.vertical, 8)
                            .background(Color.white).clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                    Spacer()

                    Text("Hi \(store.userName) !\nHow can I help you\ntoday?")
                        .font(.system(size: 28, weight: .semibold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Palette.title)

                    // Decorative bubble.
                    BubbleOrb()
                        .frame(width: 230, height: 230)
                        .padding(.top, 10)
                        .padding(.bottom, 20)

                    HStack(spacing: 14) {
                        NavigationLink(destination: ReschedulingView().environmentObject(store)) {
                            ChatEntryCard(title: "Tasks Re-\nscheduling",
                                          icon: "calendar",
                                          tint: Color(hex: 0xFF8A4A))
                        }.buttonStyle(.plain)

                        NavigationLink(destination: newConsultation()) {
                            ChatEntryCard(title: "Assignment\nConsultation",
                                          icon: "square.and.pencil",
                                          tint: Color(hex: 0x2AB79E))
                        }.buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)

                    quickBar
                        .padding(.horizontal, 20)
                        .padding(.top, 14)

                    Spacer().frame(height: 130)
                }
            }
            .navigationDestination(isPresented: $goReschedule) {
                ReschedulingView().environmentObject(store)
            }
            .navigationDestination(isPresented: $goConsult) {
                if let t = store.chatThreads.first {
                    AssignmentConsultationView(threadID: t.id).environmentObject(store)
                }
            }
            .navigationDestination(isPresented: $goListen) {
                ListeningView().environmentObject(store)
            }
            .sheet(isPresented: $showHistory) {
                ChatHistoryView().environmentObject(store)
            }
        }
    }

    @ViewBuilder private func newConsultation() -> some View {
        if let t = store.chatThreads.first {
            AssignmentConsultationView(threadID: t.id).environmentObject(store)
        } else {
            let t = store.addThread(title: "Assignment consultation")
            AssignmentConsultationView(threadID: t.id).environmentObject(store)
        }
    }

    private var quickBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Button {
                    // Start a new thread with quick text.
                    let t = store.addThread(title: "Quick question")
                    if !quickInput.isEmpty {
                        let msg = ChatMessage(role: .user, text: quickInput)
                        store.appendMessage(msg, to: t.id)
                        store.simulateBotReply(to: quickInput, in: t.id)
                        quickInput = ""
                    }
                    goConsult = true
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 30, height: 30)
                        .foregroundStyle(Palette.title)
                        .background(Color(hex: 0xEDEEF5))
                        .clipShape(Circle())
                }.buttonStyle(.plain)

                TextField("Tell me more~", text: $quickInput)
                    .font(.system(size: 14))
            }
            .padding(.horizontal, 10).frame(height: 46)
            .background(Color.white).clipShape(Capsule())

            Button { goListen = true } label: {
                Image(systemName: "mic.fill")
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(
                        LinearGradient(colors: [Palette.orange, Palette.orangeDeep],
                                       startPoint: .top, endPoint: .bottom)
                    ).clipShape(Circle())
                    .shadow(color: Palette.orangeDeep.opacity(0.4), radius: 8, y: 3)
            }.buttonStyle(.plain)
        }
    }
}

private struct ChatEntryCard: View {
    let title: String
    let icon: String
    let tint: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(tint)
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 30, height: 30)
                .background(tint.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 8))
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Palette.title)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .frame(height: 104)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
    }
}

private struct BubbleOrb: View {
    @State private var rotate = false
    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [
                    Color.white.opacity(0.95),
                    Color(hex: 0xEADFFF).opacity(0.6),
                    Color(hex: 0xCBD8FF).opacity(0.3)
                ], center: .center, startRadius: 6, endRadius: 130))
            Circle()
                .strokeBorder(
                    AngularGradient(colors: [
                        Color(hex: 0xD6B2FF), Color(hex: 0xFFE2E2), Color(hex: 0xBAD9FF),
                        Color(hex: 0xD6B2FF)
                    ], center: .center),
                    lineWidth: 4
                )
            // Highlight ellipses
            HStack(spacing: 8) {
                Capsule().fill(Color.white.opacity(0.9)).frame(width: 14, height: 38)
                Capsule().fill(Color.white.opacity(0.9)).frame(width: 14, height: 38)
            }
            .offset(x: -20, y: -10)
            .blur(radius: 0.4)
        }
        .rotationEffect(.degrees(rotate ? 360 : 0))
        .animation(.linear(duration: 40).repeatForever(autoreverses: false), value: rotate)
        .onAppear { rotate = true }
    }
}
