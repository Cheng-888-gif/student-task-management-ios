import SwiftUI

/// Voice UI — "I'm Listening..." with press-and-hold recording.
/// No real mic usage (单机、无需权限)，界面用动画和定时器模拟。
struct ListeningView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var seconds: Int = 0
    @State private var recording: Bool = false
    @State private var transcript: String = "I feel really confused about the assignment requirement, can you explain it detailedly to me ?"
    @State private var animateOrb = false

    var body: some View {
        ZStack {
            GradientBackground()
            VStack(spacing: 18) {
                Spacer().frame(height: 8)

                Text("I'm Listening...")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Palette.title)

                OrbSphere(animate: animateOrb, active: recording)
                    .frame(width: 210, height: 210)
                    .padding(.top, 10)

                transcriptCard
                    .padding(.horizontal, 28)

                Spacer()

                Text(recording ? "Release to stop" : "Press and hold")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.subtitle)

                micButton

                HStack(spacing: 36) {
                    Button { reset() } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Palette.subtitle)
                    }
                    Text(timerString)
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(Palette.title)
                    Button { send() } label: {
                        Image(systemName: "arrow.up.forward.square")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Palette.blueEnd)
                    }
                }
                .padding(.bottom, 8)

                Spacer().frame(height: 120)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                RoundedBackButton { dismiss() }
            }
        }
        .onAppear { animateOrb = true }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            if recording { seconds += 1 }
        }
    }

    private var transcriptCard: some View {
        Text(attributedTranscript)
            .font(.system(size: 14, weight: .semibold))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 18).padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 10, y: 3)
    }

    private var attributedTranscript: AttributedString {
        var str = AttributedString(transcript)
        if let range = str.range(of: "me ?") {
            str[range].foregroundColor = Palette.orangeDeep
        }
        return str
    }

    private var micButton: some View {
        Button {
            // Tap toggles; "press and hold" simulated via long press too.
            recording.toggle()
        } label: {
            Image(systemName: "waveform")
                .font(.system(size: 28, weight: .heavy))
                .foregroundStyle(.white)
                .frame(width: 76, height: 76)
                .background(
                    LinearGradient(colors: [Palette.orange, Palette.orangeDeep],
                                   startPoint: .top, endPoint: .bottom)
                )
                .clipShape(Circle())
                .shadow(color: Palette.orangeDeep.opacity(0.4), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.2)
                .onEnded { _ in recording = true }
        )
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onEnded { _ in if recording { recording = false } }
        )
    }

    private var timerString: String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func reset() {
        seconds = 0; recording = false
    }

    private func send() {
        let t = store.addThread(title: "Voice note")
        store.appendMessage(ChatMessage(role: .user, text: transcript), to: t.id)
        store.simulateBotReply(to: transcript, in: t.id)
        dismiss()
    }
}

private struct OrbSphere: View {
    let animate: Bool
    let active: Bool
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    AngularGradient(colors: [
                        Color(hex: 0xE7AFFF), Color(hex: 0xFFB3C1), Color(hex: 0x9EC3FF),
                        Color(hex: 0xB8F0FF), Color(hex: 0xE7AFFF)
                    ], center: .center)
                )
                .blur(radius: 1)
            Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 2)
            Circle()
                .fill(Color.white.opacity(0.14))
                .scaleEffect(active ? 1.12 : 1.0)
                .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: active)
        }
        .rotationEffect(.degrees(animate ? 360 : 0))
        .animation(.linear(duration: 26).repeatForever(autoreverses: false), value: animate)
    }
}
