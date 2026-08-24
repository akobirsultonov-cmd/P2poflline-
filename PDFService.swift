import UIKit
import SwiftUI

enum PDFService {
    static func transactionReceipt(tx: MoneyTransaction, client: Client?) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(tx.number).pdf")
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 842))
        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                let title: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 26)]
                let body: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 15)]
                "P2P Offline Pro".draw(at: CGPoint(x: 40, y: 40), withAttributes: title)
                "Квитанция операции".draw(at: CGPoint(x: 40, y: 82), withAttributes: body)
                let lines = [
                    "Номер: \(tx.number)",
                    "Дата: \(tx.date.formatted(date: .long, time: .shortened))",
                    "Клиент: \(client?.name ?? "Без клиента")",
                    "Тип: \(tx.type.title)",
                    "Сумма: \(tx.amount.moneyText) \(tx.currency.rawValue)",
                    "Комментарий: \(tx.comment)"
                ]
                var y: CGFloat = 130
                for line in lines {
                    line.draw(in: CGRect(x: 40, y: y, width: 515, height: 32), withAttributes: body)
                    y += 34
                }
            }
            return url
        } catch { return nil }
    }

    static func report(store: AppStore, from: Date, to: Date) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("P2P-Full-Report.pdf")
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 595, height: 842))
        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                let title: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 24)]
                let body: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12)]
                "P2P Offline Pro — Отчёт".draw(at: CGPoint(x: 36, y: 34), withAttributes: title)
                "\(from.formatted(date: .abbreviated, time: .omitted)) — \(to.formatted(date: .abbreviated, time: .omitted))"
                    .draw(at: CGPoint(x: 36, y: 70), withAttributes: body)

                var y: CGFloat = 110
                for c in Currency.allCases {
                    " \(c.rawValue): получено \(store.received(c, from: from, to: to).moneyText), выдано \(store.paid(c, from: from, to: to).moneyText), остаток \(store.cashBalance(c).moneyText)"
                        .draw(in: CGRect(x: 36, y: y, width: 520, height: 30), withAttributes: body)
                    y += 30
                }
                y += 18
                for tx in store.transactions.filter({ $0.date >= from && $0.date <= to }).prefix(20) {
                    let client = store.client(for: tx.clientID)?.name ?? "Без клиента"
                    "\(tx.number) | \(client) | \(tx.type.title) | \(tx.amount.moneyText) \(tx.currency.rawValue)"
                        .draw(in: CGRect(x: 36, y: y, width: 520, height: 26), withAttributes: body)
                    y += 26
                }
            }
            return url
        } catch { return nil }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}
