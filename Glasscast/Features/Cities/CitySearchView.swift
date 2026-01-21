import SwiftUI

struct CitySearchView: View {
    @StateObject var viewModel: CitySearchViewModel
    @FocusState private var isSearchFocused: Bool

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
                header

                searchField

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(.red.opacity(0.9))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                ScrollView {
                    VStack(spacing: 20) {
                        resultsSection
                        favoritesSection
                    }
                }
                .scrollIndicators(.hidden)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.top, 40)
            .padding(.bottom, 24)
            .onAppear {
                viewModel.loadFavorites()
            }
        }
    }
}

private extension CitySearchView {
    var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Cities")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                Text("Search & sync favorite locations")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
            }

            Spacer()

            Image(systemName: "magnifyingglass")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .padding(12)
                .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }

    var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.white.opacity(0.7))

            TextField("Search for a city", text: $viewModel.query)
                .foregroundStyle(.white)
                .tint(.white)
                .autocorrectionDisabled(true)
                .textInputAutocapitalization(.words)
                .focused($isSearchFocused)
                .onSubmit {
                    viewModel.search()
                }

            if viewModel.isSearching {
                ProgressView()
                    .tint(.white)
            } else if viewModel.query.isEmpty == false {
                Button {
                    viewModel.query = ""
                    viewModel.searchResults = []
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    var favoritesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if viewModel.favorites.isEmpty == false {
                Text("Favorites")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.white)

                VStack(spacing: 12) {
                    ForEach(viewModel.favorites) { city in
                        HStack{
                            VStack(alignment: .leading, spacing: 6) {
                                Text(city.cityName)
                                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text("\(city.lat, specifier: "%.2f"), \(city.lon, specifier: "%.2f")")
                                    .font(.system(.caption2, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let city = viewModel.favorites[index]
                            viewModel.removeFavorite(id: city.id)
                        }
                    }
                }
            }
        }
    }

    var resultsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if viewModel.searchResults.isEmpty {
                if viewModel.query.isEmpty {
                    Text("Search for a city to add it to your favorites.")
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                }
            } else {
                Text("Results")
                    .font(.system(.headline, design: .rounded, weight: .semibold))
                    .foregroundStyle(.white)

                VStack(spacing: 12) {
                    ForEach(viewModel.searchResults) { result in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(result.name)
                                    .font(.system(.subheadline, design: .rounded, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text("\(result.region), \(result.country)")
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.7))
                            }

                            Spacer()

                            Button {
                                viewModel.addFavorite(from: result)
                            } label: {
                                Image(systemName: "plus")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(.black)
                                    .padding(8)
                                    .background(
                                        Circle()
                                            .fill(.white)
                                    )
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                }
            }
        }
    }
}

#Preview {
    CitySearchView(
        viewModel: CitySearchViewModel(
            weatherService: WeatherAPIService(),
            favoritesService: CityFavoritesService()
        )
    )
}

