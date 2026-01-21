import SwiftUI

struct AuthView: View {
    @StateObject var viewModel: AuthViewModel
    var onAuthenticated: (() -> Void)? = nil
    @FocusState private var focusedField: Field?
    @State private var showPassword: Bool = false

    private enum Field {
        case email
        case password
    }

    var body: some View {
        ZStack {
            radialBackground
                .ignoresSafeArea()

            VStack(spacing: 32) {
                header

                VStack(spacing: 24) {
                    formCard
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 20)
            .padding(.top, 40)
            .padding(.bottom, 24)
        }
        .onChange(of: viewModel.isAuthenticated) { isAuthenticated in
            if isAuthenticated {
                onAuthenticated?()
            }
        }
    }
}

private extension AuthView {
    var radialBackground: some View {
        LinearGradient(
            colors: [
                Color.blue.opacity(0.9),
                Color.purple,
                Color.pink
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var header: some View {
        VStack(spacing: 12) {
            Image(systemName: "cloud.fill")
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
                .frame(width: 96, height: 96)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .strokeBorder(.white.opacity(0.1), lineWidth: 1)
                        )
                )

            VStack(spacing: 2) {
                Text("Glasscast Weather")
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                Text("Secure access to your glass ecosystem")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
    }

    var formCard: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 12) {
                Picker("", selection: $viewModel.mode) {
                    ForEach(AuthMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .glassEffect(.clear)
                .pickerStyle(.segmented)
                .onChange(of: viewModel.mode) { oldValue, newValue in
                    viewModel.errorMessage = nil
                }
                .padding(.bottom, 4)

                VStack(spacing: 14) {
                    inputField(
                        title: "Email",
                        systemImage: "at",
                        text: $viewModel.email,
                        isSecure: false
                    )
                    .focused($focusedField, equals: .email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)

                    inputField(
                        title: "Password",
                        systemImage: "key.fill",
                        text: $viewModel.password,
                        isSecure: !showPassword,
                        trailing: {
                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                        }
                    )
                    .focused($focusedField, equals: .password)
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(.red.opacity(0.9))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                focusedField = nil
                viewModel.submit()
            } label: {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.black)
                    } else {
                        Text(viewModel.mode == .signIn ? "Log In" : "Create Account")
                            .font(.system(.headline, design: .rounded, weight: .bold))
                        Image(systemName: "bolt.fill")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(.black)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.white)
                        .shadow(color: .black.opacity(0.18), radius: 20, x: 0, y: 10)
                )
            }
            .disabled(viewModel.isLoading)
        }
        .padding(22)
        .frame(maxWidth: .infinity)
        .glassEffect(
            .clear,
            in: RoundedRectangle(cornerRadius: 28, style: .continuous)
        )
    }

    @ViewBuilder
    func inputField<Trailing: View>(
        title: String,
        systemImage: String,
        text: Binding<String>,
        isSecure: Bool,
        trailing: () -> Trailing = { EmptyView() }
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.system(.caption2, design: .rounded, weight: .semibold))
                .foregroundStyle(.white.opacity(0.6))

            HStack {
                Image(systemName: systemImage)
                    .foregroundStyle(.white.opacity(0.7))
                    .frame(width: 20)

                if isSecure {
                    SecureField(title, text: text)
                        .foregroundStyle(.white)
                        .textContentType(.password)
                        .tint(.white)
                } else {
                    TextField(title, text: text)
                        .foregroundStyle(.white)
                        .textContentType(.emailAddress)
                        .tint(.white)
                }

                trailing()
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                    )
            )
        }
    }
}

#Preview {
    AuthView(viewModel: AuthViewModel(authService: SupabaseAuthService()))
}
