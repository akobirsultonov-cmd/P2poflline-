import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: AppStore
    @State private var locked = false
    @State private var selection = 0

    var body: some View {
        ZStack {
            TabView(selection: $selection) {
                DashboardView()
                    .tabItem { Label("Главная", systemImage: "house.fill") }.tag(0)
                ClientsView()
                    .tabItem { Label("Клиенты", systemImage: "person.2.fill") }.tag(1)
                TransactionsView()
                    .tabItem { Label("Операции", systemImage: "arrow.left.arrow.right") }.tag(2)
                ReportsView()
                    .tabItem { Label("Отчёты", systemImage: "chart.bar.fill") }.tag(3)
                SettingsView()
                    .tabItem { Label("Ещё", systemImage: "ellipsis.circle.fill") }.tag(4)
            }
            .tint(AppTheme.green)
            .blur(radius: locked ? 16 : 0)

            if locked {
                VStack(spacing: 18) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 58))
                        .foregroundStyle(AppTheme.green)
                    Text("P2P Offline Pro").font(.title.bold())
                    Button("Разблокировать") { unlock() }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.green)
                }
                .padding(28)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 24))
            }
        }
        .onAppear {
            if store.preferences.faceIDEnabled { locked = true; unlock() }
        }
    }

    private func unlock() {
        if store.preferences.faceIDEnabled {
            SecurityManager.authenticateFaceID { success in locked = !success }
        } else {
            locked = false
        }
    }
}
