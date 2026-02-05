import SwiftUI

struct ContentView: View {
    @StateObject private var store = SubscriptionStore()
    @State private var showAdd = false

    var body: some View {
        ZStack {
            Theme.background
                .ignoresSafeArea()

            TabView {
                HomeView(showAdd: $showAdd)
                    .tabItem { Label("Home", systemImage: "house") }

                CalendarView()
                    .tabItem { Label("Calendar", systemImage: "calendar") }

                StatsView()
                    .tabItem { Label("Stats", systemImage: "chart.bar") }
            }
            .environmentObject(store)

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(20)
                            .background(Theme.accent)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 6)
                    }
                    .accessibilityLabel("Add subscription")
                    .padding(.trailing, 20)
                    .padding(.bottom, 10)
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            AddSubscriptionView()
                .environmentObject(store)
        }
    }
}
