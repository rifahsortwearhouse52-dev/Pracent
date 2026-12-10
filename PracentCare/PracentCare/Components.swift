import SwiftUI

enum AppTime {
    static func text(hour: Int, minute: Int) -> String {
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let date = Calendar.current.date(from: components) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }
}

struct EmojiTile: View {
    let emoji: String
    var tint: Color = .leafPale
    var size: CGFloat = 44

    var body: some View {
        Text(emoji)
            .font(.system(size: size * 0.5))
            .frame(width: size, height: size)
            .background(Circle().fill(tint))
    }
}

struct SectionHeader: View {
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.ink)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.footnote)
                    .foregroundStyle(Color.leaf)
            }
        }
    }
}

struct EmptyStateCard: View {
    let emoji: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Text(emoji)
                .font(.system(size: 42))
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.ink)
            Text(message)
                .font(.footnote)
                .foregroundStyle(Color.subtle)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26)
        .card()
    }
}

struct DisclaimerFooter: View {
    var body: some View {
        Text("General guidance only — always follow your doctor's and dietitian's advice.")
            .font(.caption2)
            .foregroundStyle(Color.subtle)
            .multilineTextAlignment(.center)
            .padding(.top, 8)
    }
}
