import SwiftUI

struct SalesCardView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showAllItems = false

    let sale: Sales
    let index: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Pesanan \(index + 1)")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Spacer()

                Text("Rp\(sale.totalPrice.formattedWithSeparator())")
                    .font(.headline)
                    .foregroundStyle(.primary)
            }

            ForEach(showAllItems ? sale.items : Array(sale.items.prefix(3)), id: \.id) { item in
                HStack {
                    Text(item.product.name)
                        .foregroundStyle(.primary)
                    Spacer()
                    Text("\(item.quantity)x")
                        .foregroundStyle(.primary)
                }
            }

            if sale.items.count > 3 {
                Button {
                    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
                        showAllItems.toggle()
                    }
                } label: {
                    HStack {
                        Spacer()
                        Text(showAllItems ? "Lihat lebih sedikit" : "Lihat lebih banyak")
                            .font(.subheadline.weight(.medium))

                        Image(systemName: showAllItems ? "chevron.up" : "chevron.down")
                            .font(.caption)
                    }
                    .foregroundStyle(Color.sakoSuccessText)
                    .frame(minHeight: 44)
                    .contentShape(.rect)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
    }
}
