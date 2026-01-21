import SwiftUI

struct SettingsView: View {
    @StateObject var viewModel: SettingsViewModel

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.9),
                    Color.purple,
                    Color.pink
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                header

                ScrollView {
                    VStack(spacing: 18) {
                        preferencesCard
                        accountCard
                        signOutButton
                    }
                }
                .scrollIndicators(.hidden)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.top, 36)
            .padding(.bottom, 20)
            .onAppear {
                viewModel.load()
            }
        }
    }
}

private extension SettingsView {
    var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Settings")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                Text("Preferences & Cloud")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
            }
            Spacer()
            Image(systemName: "gearshape.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .padding(12)
                .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    var preferencesCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            labelRow(icon: "number.circle", title: "Temperature Unit", subtitle: "Celsius or Fahrenheit")
            HStack {
                Picker("", selection: $viewModel.unit) {
                    ForEach(TemperatureUnit.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .glassEffect(.clear)
                .pickerStyle(.segmented)
                .padding(.bottom, 4)
            }
            .tint(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            divider

            toggleRow(
                icon: "moon.fill",
                title: "Dark Mode",
                binding: $viewModel.darkMode
            )

            toggleRow(
                icon: "exclamationmark.triangle.fill",
                title: "Severe Alerts",
                binding: $viewModel.severeAlerts
            )
        }
        .padding(16)
        .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    var accountCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            labelRow(icon: "cloud.fill", title: "Account & Cloud")

            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .frame(width: 48, height: 48)
                    .overlay(
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white)
                    )
                    .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.userEmail.isEmpty ? "Not signed in" : viewModel.userEmail)
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(viewModel.cloudSyncStatus)
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                }

                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            divider

            HStack {
                Text("Cloud Sync")
                    .foregroundStyle(.white)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                Spacer()
                Image(systemName: "bolt.horizontal.fill")
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            HStack {
                Text("Favorite Cities")
                    .foregroundStyle(.white)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                Spacer()
                Text("\(viewModel.favoriteCount) saved")
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(.white.opacity(0.12))
                    )
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .padding(16)
        .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    var signOutButton: some View {
        Button {
            viewModel.signOut()
        } label: {
            HStack(spacing: 10) {
                if viewModel.isSigningOut {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 18, weight: .semibold))
                }
                Text("Sign Out")
                    .font(.system(.headline, design: .rounded, weight: .bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(.white)
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    func toggleRow(icon: String, title: String, binding: Binding<Bool>) -> some View {
        HStack {
            Label(title, systemImage: icon)
                .foregroundStyle(.white)
            Spacer()
            Toggle("", isOn: binding)
                .labelsHidden()
        }
        .tint(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    func labelRow(icon: String, title: String, subtitle: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.cyan)
                Text(title)
                    .foregroundStyle(.white)
                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
            }
            if let subtitle = subtitle {
                Text(subtitle)
                    .foregroundStyle(.white.opacity(0.7))
                    .font(.system(.caption2, design: .rounded))
            }
        }
    }

    var divider: some View {
        Rectangle()
            .fill(.white.opacity(0.08))
            .frame(height: 1)
    }
}

#Preview {
    SettingsView(
        viewModel: SettingsViewModel(
            authService: SupabaseAuthService(),
            favoritesService: CityFavoritesService(),
            onSignedOut: {}
        )
    )
}

