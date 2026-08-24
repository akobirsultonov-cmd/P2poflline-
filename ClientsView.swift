import SwiftUI

struct ClientsView: View {
    @EnvironmentObject var store: AppStore
    @State private var search = ""
    @State private var showAdd = false
    @State private var name = ""
    @State private var phone = ""
    @State private var note = ""

    var filtered: [Client] {
        let list = store.clients.sorted {
            if $0.isFavorite != $1.isFavorite { return $0.isFavorite && !$1.isFavorite }
            return $0.updatedAt > $1.updatedAt
        }
        guard !search.isEmpty else { return list }
        return list.filter {
            $0.name.localizedCaseInsensitiveContains(search) ||
            $0.phone.localizedCaseInsensitiveContains(search) ||
            $0.note.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { client in
                NavigationLink {
                    ClientDetailView(client: client)
                } label: {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(AppTheme.green.opacity(0.18))
                            .frame(width: 48, height: 48)
                            .overlay(Text(String(client.name.prefix(1))).font(.title3.bold()).foregroundStyle(AppTheme.green))
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(client.name).font(.headline)
                                if client.isFavorite { Image(systemName: "star.fill").foregroundStyle(AppTheme.gold) }
                            }
                            Text(client.phone).font(.caption).foregroundStyle(.secondary)
                            HStack {
                                ForEach(Currency.allCases) { c in
                                    Text("\(c.rawValue) \(store.clientBalance(client, currency: c).moneyText)")
                                        .font(.caption2)
                                        .foregroundStyle(AppTheme.currencyColor(c))
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.bg)
            .navigationTitle("Клиенты")
            .searchable(text: $search, prompt: "Имя, телефон, заметка")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAdd = true } label: { Image(systemName: "person.badge.plus") }
                }
            }
            .sheet(isPresented: $showAdd) {
                NavigationStack {
                    Form {
                        TextField("Имя", text: $name)
                        TextField("Телефон", text: $phone)
                        TextField("Заметка", text: $note)
                        Button("Сохранить") {
                            if !name.trimmingCharacters(in: .whitespaces).isEmpty {
                                _ = store.addClient(name: name, phone: phone, note: note)
                                showAdd = false
                            }
                        }
                    }
                    .navigationTitle("Новый клиент")
                }
            }
        }
    }
}

struct ClientDetailView: View {
    @EnvironmentObject var store: AppStore
    let client: Client

    var txs: [MoneyTransaction] { store.transactions.filter { $0.clientID == client.id } }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ProCard {
                    HStack {
                        Circle().fill(AppTheme.green.opacity(0.2))
                            .frame(width: 64, height: 64)
                            .overlay(Text(String(client.name.prefix(1))).font(.largeTitle.bold()).foregroundStyle(AppTheme.green))
                        VStack(alignment: .leading) {
                            Text(client.name).font(.title2.bold())
                            Text(client.phone).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button { store.toggleFavorite(client) } label: {
                            Image(systemName: client.isFavorite ? "star.fill" : "star")
                                .foregroundStyle(AppTheme.gold)
                        }
                    }
                }

                ProCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Баланс и долг").font(.headline)
                        ForEach(Currency.allCases) { c in
                            let b = store.clientBalance(client, currency: c)
                            HStack {
                                Text(c.rawValue)
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text(b.moneyText).bold().foregroundStyle(AppTheme.currencyColor(c))
                                    Text(b >= 0 ? "Клиент должен нам" : "Мы должны клиенту")
                                        .font(.caption2).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }

                ProCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("История операций").font(.headline)
                        ForEach(txs) { TransactionRow(tx: $0) }
                    }
                }

                if !client.note.isEmpty {
                    ProCard {
                        Label(client.note, systemImage: "note.text")
                    }
                }
            }
            .padding()
        }
        .background(AppTheme.bg.ignoresSafeArea())
        .navigationTitle(client.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
