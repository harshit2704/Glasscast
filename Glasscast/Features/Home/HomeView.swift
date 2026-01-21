import SwiftUI

struct HomeView: View {
    @StateObject var viewModel: HomeViewModel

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

            VStack(spacing: 24) {
                topBar

                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                } else if let weather = viewModel.weather {
                    mainCard(for: weather)
                    metricRow(for: weather)
                    Spacer()
                } else {
                    Text("No data")
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 40)
            .task {
                viewModel.load()
            }
        }
    }
}

private extension HomeView {
    var topBar: some View {
        HStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.white)
                )
                .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 22, style: .continuous))

            Spacer()

            Text("GlassCast")
                .font(.system(.title, design: .rounded, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))

            Spacer()

            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.white)
                )
                .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }

    func mainCard(for weather: WeatherAPIResponse) -> some View {
        let current = weather.current

        return VStack(spacing: 16) {
            Image(systemName: "cloud.sun.fill")
                .font(.system(size: 60))
                .foregroundStyle(.white)

            Text("\(Int(current.tempC.rounded()))°")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text(weather.location.name)
                .font(.system(.title2, design: .rounded, weight: .semibold))
                .foregroundStyle(.white)

            Text(current.condition.text)
                .font(.system(.body, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))

            if let firstDay = weather.forecast.forecastday.first?.day {
                HStack(spacing: 24) {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.up")
                        Text("\(Int(firstDay.maxTempC.rounded()))°")
                    }

                    HStack(spacing: 6) {
                        Image(systemName: "arrow.down")
                        Text("\(Int(firstDay.minTempC.rounded()))°")
                    }
                }
                .font(.system(.subheadline, design: .rounded, weight: .medium))
                .foregroundStyle(.white.opacity(0.9))
                .padding(.top, 4)
            }
        }
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .glassEffect(
            .clear,
            in: RoundedRectangle(cornerRadius: 40, style: .continuous)
        )
    }

    func metricRow(for weather: WeatherAPIResponse) -> some View {
        HStack(spacing: 16) {
            metricCard(
                title: "Humid",
                value: "\(weather.current.humidity)%",
                symbol: "drop.fill",
                tint: .blue
            )

            metricCard(
                title: "Wind",
                value: String(format: "%.0f km/h", weather.current.windKph),
                symbol: "wind",
                tint: .purple
            )

            metricCard(
                title: "UV",
                value: String(format: "%.1f", weather.current.uv),
                symbol: "sun.max.fill",
                tint: .pink
            )
        }
    }

    func metricCard(title: String, value: String, symbol: String, tint: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: symbol)
                .foregroundStyle(.white.opacity(0.9))
                .font(.system(size: 20))

            Text(title.uppercased())
                .font(.system(.caption2, design: .rounded, weight: .semibold))
                .foregroundStyle(.white.opacity(0.7))

            Text(value)
                .font(.system(.title3, design: .rounded, weight: .bold))
                .foregroundStyle(.white)
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

#Preview {
    HomeView(viewModel: HomeViewModel(weatherService: WeatherAPIService()))
}

