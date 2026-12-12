import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            CheckView()
                .tabItem { Label("Проверить", systemImage: "viewfinder") }
            NavigationStack { PointsListView() }
                .tabItem { Label("Пункты", systemImage: "mappin.and.ellipse") }
            ImpactView()
                .tabItem { Label("Мой вклад", systemImage: "leaf") }
        }
        .tint(.green)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Delivery.self, inMemory: true)
}
