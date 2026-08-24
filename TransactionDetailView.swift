import SwiftUI

struct TransactionDetailView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    let tx: MoneyTransaction
    @State private var shareURL: URL?

    var body: some View {
        List {
            Section("Операция") {
                LabeledContent("Номер", value: tx.number)
                LabeledContent("Дата", value: tx.date.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Клиент", value: store.client(for: tx.clientID)?.name ?? "Без клиента")
                LabeledContent("Тип", value: tx.type.title)
                LabeledContent("Сумма", value: "\(tx.amount.moneyText) \(tx.currency.rawValue)")
                if !tx.comment.isEmpty { LabeledContent("Комментарий", value: tx.comment) }
                if !tx.attachments.isEmpty { LabeledContent("Вложения", value: "\(tx.attachments.count)") }
            }
            Section {
                Button {
                    shareURL = PDFService.transactionReceipt(tx: tx, client: store.client(for: tx.clientID))
                } label: {
                    Label("PDF-квитанция", systemImage: "doc.richtext.fill")
                }
                Button(role: .destructive) {
                    store.delete(tx)
                    dismiss()
                } label: {
                    Label("Удалить операцию", systemImage: "trash.fill")
                }
            }
        }
        .navigationTitle("Детали")
        .sheet(item: $shareURL) { url in ShareSheet(items: [url]) }
    }
}
