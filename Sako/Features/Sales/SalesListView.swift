import SwiftUI
import SwiftData

struct SalesListView: View {
    @Query private var sales: [Sales]

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var selectedDate: Date = Date()
    @State private var showTambahPenjualan = false
    @State private var searchText: String = ""

    private var totalPenjualan: Int {
        filteredSales.reduce(0) { $0 + $1.totalPrice }
    }

    private var filteredSales: [Sales] {
        sales.filter { sale in
            let isSameDate = Calendar.current.isDate(sale.date, inSameDayAs: selectedDate)
            let matchesSearch = searchText.isEmpty || sale.productDetails.localizedCaseInsensitiveContains(searchText)
            return isSameDate && matchesSearch
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Spacer()

                Button {
                    showTambahPenjualan = true
                } label: {
                    Label("Tambah", systemImage: "plus")
                        .frame(minHeight: 44)
                }
                .foregroundStyle(.blue)
            }
            .padding(.horizontal)

            Text("Kelola Penjualan")
                .font(.title.bold())
                .padding(.horizontal)

            filterBar

            totalCard

            if filteredSales.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "cart.badge.questionmark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)

                    Text(searchText.isEmpty ? "Belum ada penjualan untuk tanggal ini." : "Pesanan tidak ditemukan.")
                        .font(.callout)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(Array(filteredSales.enumerated()), id: \.element.id) { index, sale in
                        SalesCardView(sale: sale, index: index)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .frame(maxWidth: 860)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showTambahPenjualan) {
            AddSalesView(selectedDate: selectedDate)
                .presentationDetents([.large])
        }
    }

    @ViewBuilder
    private var filterBar: some View {
        if horizontalSizeClass == .compact {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    datePicker
                    Spacer(minLength: 0)
                }

                searchField
            }
            .padding(.horizontal)
        } else {
            HStack(spacing: 12) {
                datePicker
                searchField
            }
            .padding(.horizontal)
        }
    }

    private var datePicker: some View {
        DatePicker(
            "Tanggal",
            selection: $selectedDate,
            in: ...Date(),
            displayedComponents: .date
        )
        .datePickerStyle(.compact)
        .labelsHidden()
        .environment(\.locale, Locale(identifier: "id_ID"))
        .fixedSize()
    }

    private var searchField: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

            TextField("Cari pesanan...", text: $searchText)
                .autocorrectionDisabled()
                .font(.callout)
                .submitLabel(.search)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
    }

    private var totalCard: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: "dollarsign.circle.fill")
                .foregroundStyle(.white)
                .font(.title2)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text("Total Pendapatan")
                    .font(.headline)
                    .foregroundStyle(.white)

                Text("Rp\(totalPenjualan.formattedWithSeparator())")
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.sakoGreen, in: .rect(cornerRadius: 12))
        .padding(.horizontal)
    }
}

// MARK: - Preview
#Preview {
    SalesListView()
        .modelContainer(for: [Products.self, ProductsOnSales.self, Sales.self], inMemory: true)
}
