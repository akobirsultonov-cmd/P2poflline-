import SwiftUI
import PhotosUI

struct NewTransactionView: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) var dismiss
    @State private var selectedClient: UUID?
    @State private var type: TransactionType
    @State private var amountText = ""
    @State private var currency: Currency = .USD
    @State private var comment = ""
    @State private var confirm = false
    @State private var error = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var attachment: Attachment?

    init(initialType: TransactionType = .received) {
        _type = State(initialValue: initialType)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Клиент") {
                    Picker("Клиент", selection: $selectedClient) {
                        Text("Не выбран").tag(UUID?.none)
                        ForEach(store.clients.sorted { $0.isFavorite && !$1.isFavorite }) {
                            Text($0.isFavorite ? "★ \($0.name)" : $0.name).tag(Optional($0.id))
                        }
                    }
                }

                Section("Тип операции") {
                    Picker("Тип", selection: $type) {
                        Text("Гирифтам").tag(TransactionType.received)
                        Text("Супоридам").tag(TransactionType.paid)
                    }.pickerStyle(.segmented)
                }

                Section("Сумма") {
                    TextField("10 000", text: $amountText).keyboardType(.decimalPad)
                    Picker("Валюта", selection: $currency) {
                        ForEach(Currency.allCases) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.segmented)
                }

                Section("Комментарий") {
                    TextField("Необязательно", text: $comment)
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(attachment == nil ? "Прикрепить фото/чек" : "Фото прикреплено", systemImage: "paperclip")
                    }
                    .onChange(of: selectedPhoto) { item in
                        Task {
                            if let data = try? await item?.loadTransferable(type: Data.self) {
                                attachment = Attachment(fileName: "photo.jpg", data: data, mimeType: "image/jpeg")
                            }
                        }
                    }
                }

                Section {
                    Button {
                        validate()
                    } label: {
                        Label("Проверить и сохранить", systemImage: "checkmark.shield.fill")
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .navigationTitle(type.title)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Отмена") { dismiss() } }
            }
            .confirmationDialog("Подтвердить операцию", isPresented: $confirm, titleVisibility: .visible) {
                Button("Подтвердить") { save() }
                Button("Отмена", role: .cancel) {}
            } message: {
                Text("\(store.client(for: selectedClient)?.name ?? "") • \(amountText) \(currency.rawValue)")
            }
            .alert("Ошибка", isPresented: $error) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Выберите клиента и укажите корректную сумму. Для выдачи должно хватать остатка.")
            }
        }
    }

    private func validate() {
        guard selectedClient != nil, let amount = amountText.decimalValue, amount > 0 else {
            error = true; return
        }
        if type == .paid && store.cashBalance(currency) < amount {
            error = true; return
        }
        confirm = true
    }

    private func save() {
        guard let amount = amountText.decimalValue else { return }
        store.addTransaction(
            clientID: selectedClient,
            type: type,
            amount: amount,
            currency: currency,
            comment: comment,
            attachments: attachment.map { [$0] } ?? []
        )
        dismiss()
    }
}
