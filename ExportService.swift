import Foundation

enum ExportService {
    static func csv(store: AppStore, from: Date, to: Date) -> URL? {
        var csv = "\u{FEFF}Номер,Дата,Клиент,Тип,Сумма,Валюта,Комментарий\n"
        let rows = store.transactions.filter { $0.date >= from && $0.date <= to }
        for tx in rows {
            let client = store.client(for: tx.clientID)?.name ?? ""
            let safeComment = tx.comment.replacingOccurrences(of: "\"", with: "\"\"")
            csv += "\"\(tx.number)\",\"\(tx.date.formatted())\",\"\(client)\",\"\(tx.type.title)\",\"\(tx.amount)\",\"\(tx.currency.rawValue)\",\"\(safeComment)\"\n"
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("P2P-Report.csv")
        do {
            try csv.data(using: .utf8)?.write(to: url)
            return url
        } catch {
            return nil
        }
    }
}
