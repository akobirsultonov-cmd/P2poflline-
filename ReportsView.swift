import SwiftUI
import Charts

struct ReportsView: View {
    @EnvironmentObject var store: AppStore
    @State private var range = 0
    @State private var shareURL: URL?

    var dates: (Date, Date) {
        let cal = Calendar.current
        let end = Date()
        if range == 0 {
            return (cal.startOfDay(for: end), end)
        } else if range == 1 {
            return (cal.date(byAdding: .day, value: -7, to: end)!, end)
        } else {
            return (cal.date(byAdding: .month, value: -1, to: end)!, end)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Период", selection: $range) {
                        Text("Сегодня").tag(0)
                        Text("7 дней").tag(1)
                        Text("Месяц").tag(2)
                    }.pickerStyle(.segmented)

                    ForEach(Currency.allCases) { c in
                        ProCard {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(c.rawValue).font(.title2.bold())
                                    Spacer()
                                    Text("Остаток \(store.cashBalance(c).moneyText)").bold()
                                }
                                HStack {
                                    Text("Получено +\(store.received(c, from: dates.0, to: dates.1).moneyText)")
                                        .foregroundStyle(AppTheme.green)
                                    Spacer()
                                    Text("Выдано −\(store.paid(c, from: dates.0, to: dates.1).moneyText)")
                                        .foregroundStyle(AppTheme.blue)
                                }
                            }
                        }
                    }

                    HStack {
                        Button {
                            shareURL = PDFService.report(store: store, from: dates.0, to: dates.1)
                        } label: {
                            Label("PDF", systemImage: "doc.richtext.fill")
                                .frame(maxWidth: .infinity).padding()
                                .background(AppTheme.green).foregroundStyle(.black)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }

                        Button {
                            shareURL = ExportService.csv(store: store, from: dates.0, to: dates.1)
                        } label: {
                            Label("Excel / CSV", systemImage: "tablecells.fill")
                                .frame(maxWidth: .infinity).padding()
                                .background(AppTheme.blue).foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding()
            }
            .background(AppTheme.bg.ignoresSafeArea())
            .navigationTitle("Отчёты")
            .sheet(item: $shareURL) { url in ShareSheet(items: [url]) }
        }
    }
}
