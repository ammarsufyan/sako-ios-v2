import SwiftUI

struct RevenueCard: View {
    let totalRevenue: Int
    let previousMonthRevenue: Int
    let growth: Double
    let weeklyData: [WeeklyData]

    private var difference: Int {
        abs(totalRevenue - previousMonthRevenue)
    }

    private var isPositive: Bool {
        growth >= 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Total Pendapatan Bulanan")
                .font(.title3.bold())
                .foregroundStyle(.primary)

            VStack(alignment: .leading, spacing: 4) {
                Text("Rp\(totalRevenue.formattedWithSeparator())")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Text("\(isPositive ? "↑" : "↓")Rp\(difference.formattedWithSeparator()) (\(isPositive ? "+" : "-")\(String(format: "%.1f", abs(growth)))%)")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(isPositive ? Color.sakoSuccessText : Color.sakoDangerText)
            }

            LineChartView(data: weeklyData)
                .padding(.top, 18)
                .padding(.bottom, 8)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.separator), lineWidth: 1)
        }
    }
}

struct OrdersCard: View {
    let totalOrders: Int
    let previousMonthOrders: Int
    let growth: Double
    let weeklyData: [WeeklyData]

    private var difference: Int {
        abs(totalOrders - previousMonthOrders)
    }

    private var isPositive: Bool {
        growth >= 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Total Pesanan Bulanan")
                .font(.title3.bold())
                .foregroundStyle(.primary)

            VStack(alignment: .leading, spacing: 4) {
                Text("\(totalOrders)")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)

                Text("\(isPositive ? "↑" : "↓")\(difference) (\(isPositive ? "+" : "-")\(String(format: "%.1f", abs(growth)))%)")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(isPositive ? Color.sakoSuccessText : Color.sakoDangerText)
            }
            .padding(.bottom, 6)

            BarChartView(data: weeklyData)
                .padding(.top, 18)
                .padding(.bottom, 8)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.separator), lineWidth: 1)
        }
    }
}

struct TopProductsCard: View {
    let products: [TopProduct]
    let usesCompactLayout: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Produk Terlaris Bulanan")
                .font(.title3.bold())
                .padding(.horizontal)

            if products.isEmpty {
                Text("Belum ada penjualan di bulan ini")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 30)
            } else if usesCompactLayout {
                VStack(spacing: 0) {
                    ForEach(Array(products.enumerated()), id: \.element.id) { index, product in
                        TopProductRow(product: product)

                        if index < products.count - 1 {
                            Divider()
                                .padding(.horizontal)
                        }
                    }
                }
            } else {
                HStack(alignment: .top, spacing: 0) {
                    let leftCount = (products.count + 1) / 2
                    let leftProducts = products.prefix(leftCount)

                    VStack(spacing: 0) {
                        ForEach(Array(leftProducts.enumerated()), id: \.element.id) { index, product in
                            TopProductRow(product: product)

                            if index < leftProducts.count - 1 {
                                Divider()
                                    .padding(.horizontal)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)

                    if products.count > leftCount {
                        Divider()

                        let rightProducts = products.suffix(products.count - leftCount)

                        VStack(spacing: 0) {
                            ForEach(Array(rightProducts.enumerated()), id: \.element.id) { index, product in
                                TopProductRow(product: product)

                                if index < rightProducts.count - 1 {
                                    Divider()
                                        .padding(.horizontal)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding(.vertical)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.separator), lineWidth: 1)
        }
    }
}

struct TopProductRow: View {
    let product: TopProduct

    var body: some View {
        HStack(alignment: .center) {
            Text("\(product.rank).")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 30, alignment: .leading)

            Text(product.name)
                .font(.body.bold())
                .foregroundStyle(.primary)
                .lineLimit(2)

            Spacer(minLength: 8)

            VStack(alignment: .trailing) {
                Text("Rp\(product.sales.formattedWithSeparator())")
                    .font(.subheadline)
                    .foregroundStyle(.primary)

                Text("(\(product.quantity) terjual)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}
