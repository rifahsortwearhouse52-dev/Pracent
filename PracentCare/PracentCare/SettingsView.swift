import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @ObservedObject private var notifications = NotificationManager.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    notificationCard
                    aboutCard
                    DisclaimerFooter()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(AppBackground())
            .navigationTitle("Settings")
            .onAppear { notifications.checkStatus() }
        }
    }

    private var notificationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                EmojiTile(emoji: notifications.isAuthorized ? "🔔" : "🔕", tint: notifications.isAuthorized ? .leafPale : .roseSoft, size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Reminders")
                        .font(.headline)
                        .foregroundStyle(Color.ink)
                    Text(notifications.isAuthorized ? "Notifications are on — you will be reminded on time." : "Notifications are off. Turn them on to get medicine and meal alerts.")
                        .font(.footnote)
                        .foregroundStyle(Color.subtle)
                }
                Spacer(minLength: 0)
            }

            if !notifications.isAuthorized {
                Button {
                    notifications.requestAuthorization()
                } label: {
                    Text("Enable notifications")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.leaf))
                }
            }

            Button {
                NotificationManager.sendTestNotification()
            } label: {
                Text("Send a test notification (5 sec)")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.leafDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.leafPale))
            }
            .disabled(!notifications.isAuthorized)
        }
        .card()
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "About this app")

            Text("Pracent Care is a daily companion for patients living with **pancreatitis** and **liver cirrhosis**. It keeps your medicine times, meals, water breaks and gentle activity in one place, and reminds you with notifications at the right time.")
                .font(.footnote)
                .foregroundStyle(Color.subtle)

            Divider()

            Label("No alcohol — ever", systemImage: "xmark.circle.fill")
                .font(.subheadline)
                .foregroundStyle(Color.ink)
            Label("Low fat, low salt meals", systemImage: "leaf.circle.fill")
                .font(.subheadline)
                .foregroundStyle(Color.ink)
            Label("5–6 small meals a day", systemImage: "clock.circle.fill")
                .font(.subheadline)
                .foregroundStyle(Color.ink)

            Divider()

            Text("⚠️ Medical disclaimer: This app offers general lifestyle guidance only. It is not medical advice. Always follow your doctor's prescriptions and diet plan, and contact your care team urgently for yellowing of eyes, abdominal swelling, vomiting blood, confusion or severe pain.")
                .font(.caption)
                .foregroundStyle(Color.subtle)

            Text("Version 1.0")
                .font(.caption2)
                .foregroundStyle(Color.subtle)
        }
        .card()
    }
}
