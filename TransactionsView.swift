import SwiftUI

struct TransactionsView: View {
    @EnvironmentObject var store: AppStore
    @State private var search = ""
    @State private var selectedCurrency: Currency?
    @State private var selectedType: TransactionType?
    @State private var showNew = false

    var filtered: [MoneyTransaction] {
        store.transactions.filter { tx in
            let clientName = store.client(for: tx.clientID)?.name ?? ""
            let textMatch = search.isEmpty ||
                clientName.localizedCaseInsensitiveContains(search) ||
                tx.comment.localizedCaseInsensitiveContains(search) ||
                tx.number.localizedCaseInsensitiveContains(search) ||
                tx.amount.moneyText.contains(search)
            let currencyMatch = selectedCurrency == nil || tx.currency == selectedCurrency
            let typeMatch = selectedType == nil || tx.type == selectedType
            return textMatch && currencyMatch && typeMatch
        }
    }

    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    Menu {
                        Button("Все валюты") { selectedCurrency = nil }
                        ForEach(Currency.allCases) { c in Button(c.rawValue) { selectedCurrency = c } }
                    } label: {
                        Label(selectedCurrency?.rawValue ?? "Валюта", systemImage: "line.3.horizontal.decrease.circle")
                    }

                    Menu {
                        Button("Все типы") { selectedType = nil }
                        Button("Гирифтам") { selectedType = .received }
                        Button("Супоридам") { selectedType = .paid }
                        Button("Корректировка") { selectedType = .adjustment }
                        Button("Обмен") { selectedType = .exchange }
                    } label: {
                        Label(selectedType?.title ?? "Тип", systemImage: "slider.horizontal.3")
                    }
                    Spacer()
                }
                .padding(.horizontal)

                List(filtered) { tx in
                    NavigationLink {
                        TransactionDetailView(tx: tx)
                    } label: {
                        TransactionRow(tx: tx)
                    }
                }
                .scrollContentBackground(.hidden)
                .background(AppTheme.bg)
            }
            .navigationTitle("Операции")
            .searchable(text: $search, prompt: "Клиент, номер, сумма, комментарий")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showNew = true } label: { Image(systemName: "plus.circle.fill") }
                }
            }
            .sheet(isPresented: $showNew) { NewTransactionView() }
        }
    }
}

struct TransactionRow: View {
    @EnvironmentObject var store: AppStore
    let tx: MoneyTransaction

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            VStack(alignment: .leading, spacing: 3) {
                Text(store.client(for: tx.clientID)?.name ?? tx.type.title).font(.headline)
                Text(tx.number).font(.caption2).foregroundStyle(.secondary)
                if !tx.comment.isEmpty { Text(tx.comment).font(.caption).foregroundStyle(.secondary) }
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text(amountLine).bold().foregroundStyle(color)
                Text(tx.currency.rawValue).font(.caption)
            }
        }
        .padding(.vertical, 5)
    }

    private var icon: String {
        switch tx.type {
        case .received: return "arrow.down.circle.fill"
        case .paid: return "arrow.up.circle.fill"
        case .adjustment: return "plusminus.circle.fill"
        case .exchange: return "arrow.triangle.2.circlepath.circle.fill"
        }
    }
    private var color: Color {
        switch tx.type {
        case .received: return AppTheme.green
        case .paid: return AppTheme.blue
        case .adjustment: return AppTheme.gold
        case .exchange: return AppTheme.gold
        }
    }
    private var amountLine: String {
        switch tx.type {
        case .received: return "+\(tx.amount.moneyText)"
        case .paid: return "−\(tx.amount.moneyText)"
        case .adjustment: return "\(tx.amount >= 0 ? "+" : "")\(tx.amount.moneyText)"
        case .exchange: return "−\(tx.amount.moneyText)"
        }
    }
}
