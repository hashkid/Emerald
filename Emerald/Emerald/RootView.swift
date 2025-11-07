import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "calendar") }

            ClientsView()
                .tabItem { Label("Clients", systemImage: "person.3") }

            AnalyticsView()
                .tabItem { Label("Analytics", systemImage: "chart.bar") }
        }
    }
}

