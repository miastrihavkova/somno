import SwiftUI

enum AppTab {
    case today
    case check
    case trends
    case normal
}

struct ContentView: View {
    @State private var selectedTab = AppTab.today

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView(selectedTab: $selectedTab)
                .tabItem { Label("Today", systemImage: "heart.text.square") }
                .tag(AppTab.today)
            CheckView(selectedTab: $selectedTab)
                .tabItem { Label("Check", systemImage: "smallcircle.filled.circle") }
                .tag(AppTab.check)
            TrendView()
                .tabItem { Label("Trends", systemImage: "chart.line.uptrend.xyaxis") }
                .tag(AppTab.trends)
            BaselineView()
                .tabItem { Label("Normal", systemImage: "person.crop.circle") }
                .tag(AppTab.normal)
        }
    }
}
