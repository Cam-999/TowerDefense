import SwiftUI

struct HUDView: View {
    @EnvironmentObject var gameState: GameState

    var body: some View {
        HStack(spacing: 0) {
            // Lives
            hudPill(icon: "heart.fill", value: "\(gameState.lives)", color: .tdDanger)

            Spacer()

            // Wave
            VStack(spacing: 2) {
                Text("WAVE")
                    .font(.caption2.bold())
                    .foregroundColor(.tdTextSecondary)
                Text("\(gameState.wave) / 100")
                    .font(.headline.bold())
                    .foregroundColor(.tdTextPrimary)
            }

            Spacer()

            // Gold
            hudPill(icon: "circle.fill", value: "\(gameState.gold)", color: .tdAccentAmber)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(Color.tdSurface.opacity(0.95))
    }

    private func hudPill(icon: String, value: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.subheadline)
            Text(value)
                .font(.headline.bold())
                .foregroundColor(.tdTextPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color.tdElevated)
        .cornerRadius(10)
    }
}
