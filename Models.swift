import Foundation

enum Currency: String, Codable, CaseIterable, Identifiable {
    case USD, RUB, TJS
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .USD: return "$"
        case .RUB: return "₽"
        case .TJS: return "с"
        }
    }
    var name: String {
        switch self {
        case .USD: return "Доллар США"
        case .RUB: return "Российский рубль"
        case .TJS: return "Таджикский сомони"
        }
    }
}

enum TransactionType: String, Codable, CaseIterable, Identifiable {
    case received, paid, adjustment, exchange
    var id: String { rawValue }
    var title: String {
        switch self {
        case .received: return "Гирифтам"
        case .paid: return "Супоридам"
        case .adjustment: return "Корректировка"
        case .exchange: return "Обмен"
        }
    }
    var sign: Decimal {
        switch self {
        case .received, .adjustment: return 1
        case .paid: return -1
        case .exchange: return 0
        }
    }
}

struct Client: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var phone = ""
    var note = ""
    var isFavorite = false
    var createdAt = Date()
    var updatedAt = Date()
}

struct Attachment: Identifiable, Codable, Hashable {
    var id = UUID()
    var fileName: String
    var data: Data
    var mimeType: String
}

struct MoneyTransaction: Identifiable, Codable, Hashable {
    var id = UUID()
    var number: String
    var clientID: UUID?
    var type: TransactionType
    var amount: Decimal
    var currency: Currency
    var comment = ""
    var date = Date()
    var attachments: [Attachment] = []

    // Exchange-only fields
    var exchangeTargetCurrency: Currency?
    var exchangeTargetAmount: Decimal?
}

struct AppPreferences: Codable {
    var openingBalances: [Currency: Decimal] = [.USD: 0, .RUB: 0, .TJS: 0]
    var hideAmounts = false
    var useDarkTheme = true
    var faceIDEnabled = false
    var pinEnabled = false
    var pinCode = ""
}

struct BackupPayload: Codable {
    var clients: [Client]
    var transactions: [MoneyTransaction]
    var preferences: AppPreferences
    var createdAt = Date()
}

// Future architecture
struct StaffMember: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var role: String
    var isActive = true
}

struct SyncMetadata: Codable {
    var lastSyncAt: Date?
    var deviceID: String = UUID().uuidString
    var syncEnabled = false
}
