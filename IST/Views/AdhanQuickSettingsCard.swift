import SwiftUI

struct AdhanQuickSettingsCard: View {
    @StateObject private var settings = AdhanSettings.shared
    @EnvironmentObject var themeVM: ThemeViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Adhan Settings")
                    .font(.headline)
                    .fontWeight(.bold)

                Spacer()

                Text("Per Prayer")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            VStack(spacing: 10) {
                prayerToggle("Fajr", isOn: $settings.fajrEnabled)
                prayerToggle("Dhuhr", isOn: $settings.dhuhrEnabled)
                prayerToggle("Asr", isOn: $settings.asrEnabled)
                prayerToggle("Maghrib", isOn: $settings.maghribEnabled)
                prayerToggle("Isha", isOn: $settings.ishaEnabled)
            }

            Text("Notifications still appear even if a prayer adhan is muted.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(18)
        .background(Color.cardBackground(themeVM.isNightMode))
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    private func prayerToggle(_ title: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .fontWeight(.bold)

            Spacer()

            Toggle("", isOn: isOn)
                .labelsHidden()
        }
    }
}
