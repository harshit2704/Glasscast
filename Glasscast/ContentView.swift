//
//  ContentView.swift
//  Glasscast
//
//  Created by Harshit Rastogi on 21/01/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        AuthView(
            viewModel: AuthViewModel(
                authService: SupabaseAuthService()
            )
        )
    }
}

#Preview {
    ContentView()
}
