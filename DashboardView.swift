import SwiftUI
import Charts

struct DashboardView: View {
    @EnvironmentObject var store: AppStore
    @State private var newType: TransactionType = .received
    @State private var showNew = false
    @State private var showExchange = false

    struct ChartPoint: Identifiable {
        let id = UUID()
        let day: String
        let received: Double
        let paid: Double
    }

    var chartData: [ChartPoint] {
        let cal = Calendar.current
        return (0..<7).reversed().map { offset in
            let day = cal.date(byAdding: .day, value: -offset, to: Date())!
            let start = cal.startOfDay(for: day)
            let end = cal.date(byAdding: .day, value: 1, to: start)!
            let r = store.received(.USD, from: start, to: end)
            let p = store.paid(.USD, from: start, to: end)
            return ChartPoint(day: day.formatted(.dateTime.day().month(.twoDigits)),
                              received: NSDecimalNumber(decimal: r).doubleValue,
                              paid: NSDecimalNumber(decimal: p).doubleValue)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    cashCard
                    quickActions
                    chartCard
                    todayCard
                }
                .padding()
            }
            .background(AppTheme.bg.ignoresSafeArea())
            .navigationTitle("Дашборд")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        store.preferences.hideAmounts.toggle()
                        store.save()
                    } label: {
                        Image(systemName: store.preferences.hideAmounts ? "eye.slash.fill" : "eye.fill")
                    }
                }
            }
            .sheet(isPresented: $showNew) {
                NewTransactionView(initialType: newType)
            }
            .sheet(isPresented: $showExchange) {
                ExchangeView()
            }
        }
    }

    private var cashCard: some View {
        ProCard {
            VStack(alignment: .leading, spacing: 14) {
                Label("Остаток на руках", systemImage: "wallet.pass.fill")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.green)
                ForEach(Currency.allCases) { c in
                    HStack {
                        Circle()
                            .fill(AppTheme.currencyColor(c))
                            .frame(width: 40, height: 40)
                            .overlay(Text(c.symbol).bold())
                        VStack(alignment: .leading) {
                            Text(c.rawValue).bold()
                            Text(c.name).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(store.preferences.hideAmounts ? "••••••" : store.cashBalance(c).moneyText)
                            .font(.title3.bold())
                            .foregroundStyle(AppTheme.currencyColor(c))
                    }
                }
            }
        }
    }

    private var quickActions: some View {
        HStack(spacing: 12) {
            action("Гирифтам", "arrow.down", AppTheme.green) {
                newType = .received; showNew = true
            }
            action("Супоридам", "arrow.up", AppTheme.blue) {
                newType = .paid; showNew = true
            }
            action("Обмен", "arrow.triangle.2.circlepath", AppTheme.gold) {
                showExchange = true
            }
        }
    }

    private func action(_ title: String, _ icon: String, _ color: Color, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon).font(.title2.bold())
                Text(title).font(.caption.bold())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(color.opacity(0.16))
            .foregroundStyle(color)
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.25), value: showNew)
    }

    private var chartCard: some View {
        ProCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("USD за 7 дней").font(.headline)
                Chart(chartData) { item in
                    LineMark(x: .value("День", item.day), y: .value("Получено", item.received))
                        .foregroundStyle(AppTheme.green)
                    LineMark(x: .value("День", item.day), y: .value("Выдано", item.paid))
                        .foregroundStyle(AppTheme.blue)
                }
                .frame(height: 180)
            }
        }
    }

    private var todayCard: some View {
        let start = Calendar.current.startOfDay(for: Date())
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start)!
        return ProCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Сводка за сегодня").font(.headline)
                ForEach(Currency.allCases) { c in
                    HStack {
                        Text(c.rawValue).bold()
                        Spacer()
                        Text("+\(store.received(c, from: start, to: end).moneyText)")
                            .foregroundStyle(AppTheme.green)
                        Text("−\(store.paid(c, from: start, to: end).moneyText)")
                            .foregroundStyle(AppTheme.blue)
                    }
                }
            }
        }
    }
}
