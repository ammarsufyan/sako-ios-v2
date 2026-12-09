import SwiftUI
import SwiftData

struct SalesProductCardView: View {
    let product: Products
    let quantity: Int
    let onQuantityChange: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(product.name)
                .font(.headline)
                .foregroundStyle(.primary)

            HStack {
                Text("Rp\(product.price.formattedWithSeparator())")
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)

                Spacer()

                quantityControls
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
    }

    @ViewBuilder
    private var quantityControls: some View {
        if quantity > 0 {
            HStack(spacing: 8) {
                Button {
                    onQuantityChange(max(quantity - 1, 0))
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(Color.sakoDangerText)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Kurangi jumlah \(product.name)")

                Text("\(quantity)")
                    .font(.body)
                    .monospacedDigit()
                    .frame(minWidth: 30)
                    .accessibilityLabel("Jumlah \(quantity)")

                Button {
                    onQuantityChange(quantity + 1)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(Color.sakoSuccessText)
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Tambah jumlah \(product.name)")
            }
        } else {
            Button {
                onQuantityChange(1)
            } label: {
                Image(systemName: "plus.circle")
                    .font(.title3)
                    .foregroundStyle(.blue)
                    .frame(width: 44, height: 44)
                    .contentShape(.rect)
            }
            .accessibilityLabel("Tambah \(product.name) ke pesanan")
        }
    }
}
