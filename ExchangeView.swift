import SwiftUI

struct ExchangeView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State private var from: Currency = .USD
    @State private var to: Currency = .RUB
    @State private var fromAmount = ""
    @State private var toAmount = ""
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Отдать") {
                    Picker("Валюта", selection: $from) {
                        ForEach(Currency.allCases) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Сумма", text: $fromAmount).keyboardType(.decimalPad)
                }
                Section("Получить") {
                    Picker("Валюта", selection: $to) {
                        ForEach(Currency.allCases) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Сумма", text: $toAmount).keyboardType(.decimalPad)
                }
                Section("Комментарий") { TextField("Необязательно", text: $note) }
                Button("Сохранить обмен") {
                    if let a = fromAmount.decimalValue, let b = toAmount.decimalValue, a > 0, b > 0, from != to {
                        store.addExchange(from: from, fromAmount: a, to: to, toAmount: b, comment: note)
                        dismiss()
                    }
                }
            }
            .navigationTitle("Обмен валют")
        }
    }
}

struct AdjustmentView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State private var currency: Currency = .USD
    @State private var amount = ""
    @State private var reason = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("Валюта", selection: $currency) {
                    ForEach(Currency.allCases) { Text($0.rawValue).tag($0) }
                }
                TextField("Изменение, например 50 или -50", text: $amount).keyboardType(.numbersAndPunctuation)
                TextField("Причина", text: $reason)
                Button("Сохранить корректировку") {
                    if let value = amount.decimalValue, value != 0, !reason.isEmpty {
                        store.addTransaction(clientID: nil, type: .adjustment, amount: value, currency: currency, comment: reason)
                        dismiss()
                    }
                }
            }
            .navigationTitle("Корректировка кассы")
        }
    }
}
