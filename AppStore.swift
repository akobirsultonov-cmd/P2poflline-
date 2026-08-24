import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var clients: [Client] = []
    @Published var transactions: [MoneyTransaction] = []
    @Published var preferences = AppPreferences()

    private let saveURL: URL

    init() {
        saveURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("p2p_pro_data.json")
        load()
        seedIfNeeded()
    }

    func client(for id: UUID?) -> Client? {
        guard let id else { return nil }
        return clients.first { $0.id == id }
    }

    func addClient(name: String, phone: String = "", note: String = "") -> Client {
        let c = Client(name: name, phone: phone, note: note)
        clients.append(c)
        save()
        return c
    }

    func toggleFavorite(_ client: Client) {
        guard let i = clients.firstIndex(where: { $0.id == client.id }) else { return }
        clients[i].isFavorite.toggle()
        clients[i].updatedAt = Date()
        save()
    }

    func nextTransactionNumber() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyyMMdd"
        let prefix = "OP-\(f.string(from: Date()))"
        let count = transactions.filter { $0.number.hasPrefix(prefix) }.count + 1
        return String(format: "%@-%04d", prefix, count)
    }

    func addTransaction(clientID: UUID?, type: TransactionType, amount: Decimal, currency: Currency, comment: String, attachments: [Attachment] = []) {
        let tx = MoneyTransaction(
            number: nextTransactionNumber(),
            clientID: clientID,
            type: type,
            amount: amount,
            currency: currency,
            comment: comment,
            attachments: attachments
        )
        transactions.insert(tx, at: 0)
        save()
    }

    func addExchange(from: Currency, fromAmount: Decimal, to: Currency, toAmount: Decimal, comment: String) {
        let tx = MoneyTransaction(
            number: nextTransactionNumber(),
            clientID: nil,
            type: .exchange,
            amount: fromAmount,
            currency: from,
            comment: comment,
            exchangeTargetCurrency: to,
            exchangeTargetAmount: toAmount
        )
        transactions.insert(tx, at: 0)
        save()
    }

    func cashBalance(_ currency: Currency) -> Decimal {
        var value = preferences.openingBalances[currency] ?? 0
        for tx in transactions {
            if tx.type == .exchange {
                if tx.currency == currency { value -= tx.amount }
                if tx.exchangeTargetCurrency == currency { value += tx.exchangeTargetAmount ?? 0 }
            } else if tx.currency == currency {
                value += tx.amount * tx.type.sign
            }
        }
        return value
    }

    func clientBalance(_ client: Client, currency: Currency) -> Decimal {
        transactions.filter { $0.clientID == client.id && $0.currency == currency }
            .reduce(0) { $0 + ($1.amount * $1.type.sign) }
    }

    func received(_ currency: Currency, from start: Date? = nil, to end: Date? = nil) -> Decimal {
        transactions.filter {
            $0.type == .received &&
            $0.currency == currency &&
            (start == nil || $0.date >= start!) &&
            (end == nil || $0.date <= end!)
        }.reduce(0) { $0 + $1.amount }
    }

    func paid(_ currency: Currency, from start: Date? = nil, to end: Date? = nil) -> Decimal {
        transactions.filter {
            $0.type == .paid &&
            $0.currency == currency &&
            (start == nil || $0.date >= start!) &&
            (end == nil || $0.date <= end!)
        }.reduce(0) { $0 + $1.amount }
    }

    func delete(_ tx: MoneyTransaction) {
        transactions.removeAll { $0.id == tx.id }
        save()
    }

    func setOpeningBalance(_ amount: Decimal, currency: Currency) {
        preferences.openingBalances[currency] = amount
        save()
    }

    func backupData() -> Data? {
        try? JSONEncoder().encode(BackupPayload(clients: clients, transactions: transactions, preferences: preferences))
    }

    func restore(from data: Data) throws {
        let payload = try JSONDecoder().decode(BackupPayload.self, from: data)
        clients = payload.clients
        transactions = payload.transactions
        preferences = payload.preferences
        save()
    }

    func save() {
        do {
            let payload = BackupPayload(clients: clients, transactions: transactions, preferences: preferences)
            let data = try JSONEncoder().encode(payload)
            try data.write(to: saveURL, options: .atomic)
        } catch {
            print("Save error:", error)
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: saveURL),
              let payload = try? JSONDecoder().decode(BackupPayload.self, from: data) else { return }
        clients = payload.clients
        transactions = payload.transactions
        preferences = payload.preferences
    }

    private func seedIfNeeded() {
        guard clients.isEmpty && transactions.isEmpty else { return }
        let r = Client(name: "Равшан", phone: "+992 90 123 45 67", note: "Надежный клиент", isFavorite: true)
        let z = Client(name: "Зафар", phone: "+992 91 234 56 78")
        clients = [r, z]
        preferences.openingBalances = [.USD: 12000, .RUB: 620000, .TJS: 98400]
        transactions = [
            MoneyTransaction(number: "OP-20260824-0001", clientID: r.id, type: .received, amount: 10000, currency: .USD, comment: "Поступление от клиента"),
            MoneyTransaction(number: "OP-20260824-0002", clientID: z.id, type: .paid, amount: 12000, currency: .USD, comment: "Выдача клиенту")
        ]
        save()
    }
}

extension Decimal {
    var moneyText: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        formatter.maximumFractionDigits = 2
        return formatter.string(from: self as NSDecimalNumber) ?? "\(self)"
    }
}

extension String {
    var decimalValue: Decimal? {
        Decimal(string: replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: "."))
    }
}
