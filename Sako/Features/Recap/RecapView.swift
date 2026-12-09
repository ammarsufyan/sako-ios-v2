import SwiftUI
import SwiftData
import Charts

struct RecapView: View {
    // MARK: - State
    @State private var selectedDate = Date()
    @State private var isDatePickerPresented = false
    @State private var showShareSheet = false
    @State private var pdfData: Data?
    @State private var isGeneratingPDF = false
    @State private var showExportError = false

    // MARK: - Environment
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Query data transaksi dari SwiftData
    @Query(sort: \Sales.date) private var allSales: [Sales]

    // MARK: - Data Filtering dan Kalkulasi

    // Mendapatkan daftar transaksi sesuai bulan yang dipilih
    private var filteredSales: [Sales] {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: selectedDate)

        return allSales.filter { sale in
            let saleComponents = calendar.dateComponents([.year, .month], from: sale.date)
            return saleComponents.year == components.year && saleComponents.month == components.month
        }
    }

    // Mendapatkan daftar transaksi dari bulan sebelumnya (untuk perbandingan)
    private var previousMonthSales: [Sales] {
        let calendar = Calendar.current
        guard let previousMonth = calendar.date(byAdding: .month, value: -1, to: selectedDate) else {
            return []
        }

        let components = calendar.dateComponents([.year, .month], from: previousMonth)

        return allSales.filter { sale in
            let saleComponents = calendar.dateComponents([.year, .month], from: sale.date)
            return saleComponents.year == components.year && saleComponents.month == components.month
        }
    }

    // Menghitung total pendapatan bulan yang dipilih
    private var totalRevenue: Int {
        filteredSales.reduce(0) { $0 + $1.totalPrice }
    }

    // Menghitung total pendapatan bulan sebelumnya
    private var previousMonthRevenue: Int {
        previousMonthSales.reduce(0) { $0 + $1.totalPrice }
    }

    // Menghitung total jumlah pesanan bulan yang dipilih
    private var totalOrders: Int {
        filteredSales.count
    }

    // Menghitung total jumlah pesanan bulan sebelumnya
    private var previousMonthOrders: Int {
        previousMonthSales.count
    }

    // MARK: - Perhitungan Pertumbuhan

    // Persentase pertumbuhan pendapatan dibanding bulan lalu
    private var revenueGrowth: Double {
        guard previousMonthRevenue > 0 else { return 0 }
        return Double(totalRevenue - previousMonthRevenue) / Double(previousMonthRevenue) * 100
    }

    // Persentase pertumbuhan jumlah pesanan dibanding bulan lalu
    private var ordersGrowth: Double {
        guard previousMonthOrders > 0 else { return 0 }
        return Double(totalOrders - previousMonthOrders) / Double(previousMonthOrders) * 100
    }

    // MARK: - Data untuk Charts

    // Menyiapkan data pendapatan mingguan untuk chart
    private var weeklyRevenueData: [WeeklyData] {
        let weeklyData = groupSalesByWeek(filteredSales)

        return (1...4).map { week in
            let weekRevenue = weeklyData[week] ?? 0
            return WeeklyData(week: "Minggu \(week)", value: weekRevenue)
        }
    }

    // Menyiapkan data pesanan mingguan untuk chart
    private var weeklyOrdersData: [WeeklyData] {
        let weeklyData = groupOrdersByWeek(filteredSales)

        return (1...4).map { week in
            let weekOrders = weeklyData[week] ?? 0
            return WeeklyData(week: "Minggu \(week)", value: weekOrders)
        }
    }

    // MARK: - Produk Terlaris

    private struct ProductSalesTotal {
        let name: String
        var sales: Int
        var quantity: Int
    }

    // Menghitung dan menyusun data produk terlaris berdasarkan nilai penjualan
    private var topProducts: [TopProduct] {
        var productSales: [UUID: ProductSalesTotal] = [:]

        for sale in filteredSales {
            for item in sale.items {
                let productId = item.product.id
                let itemPrice = item.priceAtSale * item.quantity
                let itemQuantity = item.quantity

                if var existing = productSales[productId] {
                    existing.sales += itemPrice
                    existing.quantity += itemQuantity
                    productSales[productId] = existing
                } else {
                    productSales[productId] = ProductSalesTotal(
                        name: item.product.name,
                        sales: itemPrice,
                        quantity: itemQuantity
                    )
                }
            }
        }

        let sorted = productSales.values.sorted { $0.sales > $1.sales }

        return sorted.prefix(10).enumerated().map { index, product in
            TopProduct(
                rank: index + 1,
                name: product.name,
                sales: product.sales,
                quantity: product.quantity
            )
        }
    }

    private var usesCompactLayout: Bool {
        horizontalSizeClass == .compact
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            VStack(spacing: 20) {
                header

                ScrollView {
                    VStack(spacing: 20) {
                        summaryCards
                        TopProductsCard(products: topProducts, usesCompactLayout: usesCompactLayout)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .frame(maxWidth: 900)
            .frame(maxWidth: .infinity)
            .background(Color(.systemGroupedBackground))

            // Latar gelap saat pemilih bulan ditampilkan
            if isDatePickerPresented && !isGeneratingPDF {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation {
                            isDatePickerPresented = false
                        }
                    }
                    .accessibilityHidden(true)
            }

            if isGeneratingPDF {
                LoadingOverlay()
            }
        }
        .animation(reduceMotion ? nil : .easeInOut, value: isDatePickerPresented)
        .sheet(isPresented: $showShareSheet) {
            if let pdfData {
                PDFShareSheet(pdf: pdfData, subject: "Rekapan \(formattedDate(selectedDate))")
            }
        }
        .alert("PDF Error", isPresented: $showExportError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Gagal membuat PDF. Silakan coba lagi.")
        }
        .onAppear {
            updateWidgetData()
        }
        .onChange(of: selectedDate) { _, _ in
            updateWidgetData()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 12) {
            DatePickerButton()
            Spacer(minLength: 8)
            DownloadButton(showTitle: !usesCompactLayout)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    @ViewBuilder
    private var summaryCards: some View {
        let revenueCard = RevenueCard(
            totalRevenue: totalRevenue,
            previousMonthRevenue: previousMonthRevenue,
            growth: revenueGrowth,
            weeklyData: weeklyRevenueData
        )
        let ordersCard = OrdersCard(
            totalOrders: totalOrders,
            previousMonthOrders: previousMonthOrders,
            growth: ordersGrowth,
            weeklyData: weeklyOrdersData
        )

        if usesCompactLayout {
            VStack(spacing: 20) {
                revenueCard
                ordersCard
            }
        } else {
            HStack(alignment: .top, spacing: 20) {
                revenueCard
                ordersCard
            }
        }
    }

    // MARK: - Fungsi Pengelompokan Data

    // Mengelompokkan pendapatan berdasarkan minggu dalam bulan
    // Minggu 1: tanggal 1-7, Minggu 2: 8-14, Minggu 3: 15-21, Minggu 4: 22-31
    private func groupSalesByWeek(_ sales: [Sales]) -> [Int: Int] {
        let calendar = Calendar.current
        var weeklyRevenue: [Int: Int] = [:]

        for weekIndex in 1...4 {
            weeklyRevenue[weekIndex] = 0
        }

        for sale in sales {
            let dayOfMonth = calendar.component(.day, from: sale.date)
            let weekIndex: Int
            if dayOfMonth <= 7 {
                weekIndex = 1
            } else if dayOfMonth <= 14 {
                weekIndex = 2
            } else if dayOfMonth <= 21 {
                weekIndex = 3
            } else {
                weekIndex = 4
            }

            weeklyRevenue[weekIndex, default: 0] += sale.totalPrice
        }

        return weeklyRevenue
    }

    // Mengelompokkan jumlah pesanan berdasarkan minggu dalam bulan
    private func groupOrdersByWeek(_ sales: [Sales]) -> [Int: Int] {
        let calendar = Calendar.current
        var weeklyOrders: [Int: Int] = [:]

        for weekIndex in 1...4 {
            weeklyOrders[weekIndex] = 0
        }

        for sale in sales {
            let dayOfMonth = calendar.component(.day, from: sale.date)
            let weekIndex: Int
            if dayOfMonth <= 7 {
                weekIndex = 1
            } else if dayOfMonth <= 14 {
                weekIndex = 2
            } else if dayOfMonth <= 21 {
                weekIndex = 3
            } else {
                weekIndex = 4
            }

            weeklyOrders[weekIndex, default: 0] += 1
        }

        return weeklyOrders
    }

    // MARK: - Komponen UI

    private func DatePickerButton() -> some View {
        Button {
            withAnimation {
                isDatePickerPresented.toggle()
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "calendar")
                Text(formattedDate(selectedDate))
                Image(systemName: "chevron.down")
                    .rotationEffect(.degrees(isDatePickerPresented ? 180 : 0))
            }
            .font(.body)
            .foregroundStyle(.primary)
            .padding(.horizontal, 10)
            .frame(minHeight: 44)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.separator), lineWidth: 1)
            }
        }
        .accessibilityHint("Pilih bulan dan tahun")
        .buttonStyle(.plain)
        .popover(isPresented: $isDatePickerPresented) {
            MonthYearPicker(selectedDate: $selectedDate)
                .frame(width: 300, height: 216)
                .padding()
                .presentationCompactAdaptation(.sheet)
                .presentationDetents([.height(340)])
        }
    }

    private func DownloadButton(showTitle: Bool) -> some View {
        Button {
            exportToPDF()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "square.and.arrow.down")
                    .accessibilityHidden(true)

                if showTitle {
                    Text("Download Rekapan")
                }
            }
            .font(.body)
            .foregroundStyle(.primary)
            .padding(.horizontal, 10)
            .frame(minHeight: 44)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color(.separator), lineWidth: 1)
            }
        }
        .accessibilityLabel("Unduh rekapan PDF")
        .buttonStyle(.plain)
        .disabled(isGeneratingPDF)
    }

    // MARK: - Ekspor PDF

    private func exportToPDF() {
        guard !isGeneratingPDF else { return }

        isDatePickerPresented = false
        isGeneratingPDF = true

        let printableView = VStack(spacing: 30) {
            HStack {
                Text(formattedDate(selectedDate))
                    .font(.largeTitle.bold())
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)

            VStack(spacing: 20) {
                HStack(alignment: .top, spacing: 20) {
                    RevenueCard(
                        totalRevenue: totalRevenue,
                        previousMonthRevenue: previousMonthRevenue,
                        growth: revenueGrowth,
                        weeklyData: weeklyRevenueData
                    )
                    OrdersCard(
                        totalOrders: totalOrders,
                        previousMonthOrders: previousMonthOrders,
                        growth: ordersGrowth,
                        weeklyData: weeklyOrdersData
                    )
                }
                .padding(.horizontal, 20)

                TopProductsCard(products: topProducts, usesCompactLayout: false)
                    .padding(.horizontal, 20)
            }
            .padding(.bottom, 20)
        }
        .frame(width: 1000)
        .padding(.horizontal, 40)
        .padding(.vertical, 30)
        .background(Color.white)
        .environment(\.colorScheme, .light)

        Task { @MainActor in
            defer { isGeneratingPDF = false }

            guard let data = RecapExporter.makePDF(content: printableView) else {
                showExportError = true
                return
            }

            pdfData = data
            showShareSheet = true
        }
    }

    // MARK: - Helpers

    // Format tanggal menjadi "Bulan Tahun" dalam Bahasa Indonesia
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date).capitalized
    }

    private func updateWidgetData() {
        WidgetDataManager.shared.updateWidgetWithRecapData(
            totalRevenue: totalRevenue,
            previousMonthRevenue: previousMonthRevenue,
            date: selectedDate
        )
    }
}

// Model data untuk produk terlaris
struct TopProduct: Identifiable {
    let id = UUID()
    let rank: Int
    let name: String
    let sales: Int
    let quantity: Int
}

#Preview {
    RecapView()
        .modelContainer(for: [Products.self, ProductsOnSales.self, Sales.self], inMemory: true)
}
