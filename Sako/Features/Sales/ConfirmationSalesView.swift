import SwiftUI
import SwiftData

struct ConfirmationSalesView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var isSaving = false
    @State private var saveErrorMessage = ""
    @State private var showSaveError = false

    let selectedDate: Date
    let selectedItems: [Products: Int]
    let onSave: () -> Void

    private var totalHarga: Int {
        selectedItems.reduce(0) { result, entry in
            let (product, quantity) = entry
            return result + (product.price * quantity)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button("Batal") { dismiss() }
                    .foregroundStyle(.blue)
                    .frame(minHeight: 44)
                    .disabled(isSaving)

                Spacer()
            }
            .padding(.horizontal)
            .padding(.top)

            Text("Konfirmasi Penjualan")
                .font(.title.bold())
                .padding(.horizontal)

            List {
                ForEach(Array(selectedItems.keys), id: \.id) { product in
                    let quantity = selectedItems[product] ?? 0
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(product.name)
                                .font(.headline)
                            Text("Rp\(product.price.formattedWithSeparator()) × \(quantity)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text("Rp\((product.price * quantity).formattedWithSeparator())")
                            .bold()
                    }
                    .padding(.vertical, 8)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .padding(.horizontal)

            HStack {
                Text("Total")
                    .font(.title3.bold())
                Spacer()
                Text("Rp\(totalHarga.formattedWithSeparator())")
                    .font(.title2.bold())
            }
            .padding(.horizontal)

            Button {
                saveTransaction()
            } label: {
                HStack {
                    Spacer()
                    if isSaving {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Selesai")
                            .font(.title2.bold())
                    }
                    Spacer()
                }
                .foregroundStyle(.white)
                .padding()
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Color.sakoGreen, in: .rect(cornerRadius: 12))
                .padding(.horizontal)
                .padding(.bottom, 16)
            }
            .disabled(isSaving)
        }
        .frame(maxWidth: 760)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGroupedBackground))
        .frame(idealWidth: 700, maxWidth: 760, idealHeight: 480, maxHeight: 600)
        .contentSizedSheet()
        .alert("Gagal Menyimpan", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage)
        }
    }

    private func saveTransaction() {
        guard !isSaving else { return }
        isSaving = true

        let sale = Sales(date: selectedDate)

        for (product, quantity) in selectedItems where quantity > 0 {
            let item = ProductsOnSales(product: product, quantity: quantity, priceAtSale: product.price)
            sale.items.append(item)
        }

        context.insert(sale)

        do {
            try context.save()
            isSaving = false
            onSave()
            dismiss()
        } catch {
            saveErrorMessage = error.localizedDescription
            showSaveError = true
            isSaving = false
        }
    }
}
