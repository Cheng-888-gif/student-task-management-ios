import SwiftUI

/// Chat conversation screen — assignment consultation.
struct AssignmentConsultationView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let threadID: UUID

    @State private var input: String = ""
    @State private var isThinking: Bool = false
    @FocusState private var focused: Bool

    private var thread: ChatThread? { store.chatThreads.first { $0.id == threadID } }

    var body: some View {
        ZStack {
            GradientBackground()
            VStack(spacing: 0) {
                messagesList
                composer
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
            }
            .padding(.bottom, 120)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                RoundedBackButton { dismiss() }
            }
            ToolbarItem(placement: .principal) {
                Text(thread?.title ?? "Assignment consultation")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Palette.title)
            }
        }
    }

    private var messagesList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 12) {
                    if let thread {
                        ForEach(thread.messages) { msg in
                            MessageBubble(message: msg).id(msg.id)
                        }
                    }
                    if isThinking { TypingBubble().id("typing") }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
            }
            .onChange(of: thread?.messages.count ?? 0) { _ in
                withAnimation { proxy.scrollTo(thread?.messages.last?.id ?? UUID(), anchor: .bottom) }
            }
        }
    }

    private var composer: some View {
        HStack(spacing: 10) {
            HStack {
                Button {
                    // Attach placeholder (单机、无附件)
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 30, height: 30)
                        .foregroundStyle(Palette.title)
                        .background(Color(hex: 0xEDEEF5)).clipShape(Circle())
                }.buttonStyle(.plain)
                TextField("Message", text: $input)
                    .focused($focused)
                    .submitLabel(.send)
                    .onSubmit(send)
            }
            .padding(.horizontal, 10).frame(height: 46)
            .background(Color.white).clipShape(Capsule())

            Button(action: send) {
                Image(systemName: "paperplane.fill")
                    .foregroundStyle(.white)
                    .frame(width: 46, height: 46)
                    .background(
                        LinearGradient(colors: [Palette.blueStart, Palette.blueEnd],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .clipShape(Circle())
            }.buttonStyle(.plain)
            .disabled(input.trimmingCharacters(in: .whitespaces).isEmpty)
            .opacity(input.trimmingCharacters(in: .whitespaces).isEmpty ? 0.4 : 1)
        }
    }

    private func send() {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        input = ""
        store.appendMessage(ChatMessage(role: .user, text: text), to: threadID)
        isThinking = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            store.appendMessage(
                ChatMessage(role: .bot, text: AppStore.generateBotReply(to: text, userName: store.userName)),
                to: threadID
            )
            isThinking = false
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.role == .user { Spacer(minLength: 40) }

            Text(message.text)
                .font(.system(size: 14))
                .foregroundStyle(message.role == .user ? .white : Palette.title)
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(
                    Group {
                        if message.role == .user {
                            LinearGradient(colors: [Palette.blueStart, Palette.blueEnd],
                                           startPoint: .leading, endPoint: .trailing)
                        } else {
                            Color.white
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .shadow(color: .black.opacity(0.05), radius: 4, y: 1)

            if message.role == .bot { Spacer(minLength: 40) }
        }
    }
}

struct TypingBubble: View {
    @State private var frame = 0
    var body: some View {
        HStack {
            HStack(spacing: 4) {
                Text("I'm checking your assignment requirements now, wait for a moment ")
                    .font(.system(size: 14)).foregroundStyle(Palette.title)
                ForEach(0..<3) { i in
                    Circle()
                        .fill(Palette.subtitle)
                        .frame(width: 5, height: 5)
                        .opacity(frame == i ? 1 : 0.3)
                }
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(Color.white).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            Spacer(minLength: 40)
        }
        .onReceive(Timer.publish(every: 0.35, on: .main, in: .common).autoconnect()) { _ in
            frame = (frame + 1) % 3
        }
    }
}

// MARK: - History

struct ChatHistoryView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(store.chatThreads) { t in
                            NavigationLink {
                                AssignmentConsultationView(threadID: t.id).environmentObject(store)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(t.title).font(.system(size: 15, weight: .semibold))
                                            .foregroundStyle(Palette.title)
                                        Text(t.messages.last?.text ?? "New conversation")
                                            .font(.system(size: 12)).lineLimit(1)
                                            .foregroundStyle(Palette.subtitle)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").foregroundStyle(Palette.subtitle)
                                }
                                .padding(14)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16).padding(.top, 14)
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
