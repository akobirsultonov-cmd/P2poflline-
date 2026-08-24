import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject var store: AppStore
    @State private var showAdjustment = false
    @State private var exportURL: URL?
    @State private var importing = false
    @State private var tempBalances: [Currency: String] = [:]
    @State private var pin = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Начальный остаток кассы") {
                    ForEach(Currency.allCases) { c in
                        HStack {
                            Text(c.rawValue)
                            Spacer()
                            TextField(store.preferences.openingBalances[c]?.moneyText ?? "0",
                                      text: Binding(
                                        get: { tempBalances[c] ?? "" },
                                        set: { tempBalances[c] = $0 }
                                      ))
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                    Button("Сохранить начальные остатки") {
                        for c in Currency.allCases {
                            if let v = tempBalances[c]?.decimalValue {
                                store.preferences.openingBalances[c] = v
                            }
                        }
                        store.save()
                    }
                    Button("Корректировка кассы") { showAdjustment = true }
                }

                Section("Безопасность") {
                    Toggle("Face ID", isOn: Binding(
                        get: { store.preferences.faceIDEnabled },
                        set: { store.preferences.faceIDEnabled = $0; store.save() }
                    ))
                    Toggle("Скрывать суммы", isOn: Binding(
                        get: { store.preferences.hideAmounts },
                        set: { store.preferences.hideAmounts = $0; store.save() }
                    ))
                    Toggle("PIN-код", isOn: Binding(
                        get: { store.preferences.pinEnabled },
                        set: { store.preferences.pinEnabled = $0; store.save() }
                    ))
                    if store.preferences.pinEnabled {
                        SecureField("PIN", text: $pin)
                            .keyboardType(.numberPad)
                        Button("Сохранить PIN") {
                            store.preferences.pinCode = String(pin.prefix(6))
                            store.save()
                        }
                    }
                }

                Section("Внешний вид") {
                    Toggle("Тёмная тема", isOn: Binding(
                        get: { store.preferences.useDarkTheme },
                        set: { store.preferences.useDarkTheme = $0; store.save() }
                    ))
                }

                Section("Данные") {
                    Button {
                        if let data = store.backupData() {
                            let url = FileManager.default.temporaryDirectory.appendingPathComponent("P2P-Backup.json")
                            try? data.write(to: url)
                            exportURL = url
                        }
                    } label: {
                        Label("Создать резервную копию", systemImage: "externaldrive.badge.plus")
                    }

                    Button {
                        importing = true
                    } label: {
                        Label("Восстановить из копии", systemImage: "arrow.counterclockwise.icloud")
                    }
                }

                Section("Будущее") {
                    Label("Сотрудники и роли — архитектура готова", systemImage: "person.3.fill")
                    Label("Синхронизация — архитектура готова", systemImage: "icloud.fill")
                }

                Section("О приложении") {
                    LabeledContent("Версия", value: "2.0")
                }
            }
            .navigationTitle("Настройки и инструменты")
            .sheet(isPresented: $showAdjustment) { AdjustmentView() }
            .sheet(item: $exportURL) { ShareSheet(items: [$0]) }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                if case .success(let url) = result,
                   let data = try? Data(contentsOf: url) {
                    try? store.restore(from: data)
                }
            }
        }
    }
}
