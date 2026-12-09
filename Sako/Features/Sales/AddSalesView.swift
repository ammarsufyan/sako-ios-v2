import SwiftUI
import SwiftData

struct AddSalesView: View {
    @Query private var allProducts: [Products]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var selectedItems: [Products: Int] = [:]
    @State private var searchText = ""
    @State private var showConfirmationSheet = false

    let selectedDate: Date

    private var filteredProducts: [Products] {
        if searchText.isEmpty {
            return allProducts
        }
        return allProducts.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    private var totalItems: Int {
        selectedItems.values.reduce(0, +)
    }

    private var totalPrice: Int {
        selectedItems.reduce(0) { $0 + $1.value * $1.key.price }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button("Batal") { dismiss() }
                    .foregroundStyle(.blue)
                    .frame(minHeight: 44)
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top)

            Text("Tambah Penjualan")
                .font(.title.bold())
                .padding(.horizontal)

            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)

                TextField("Cari produk...", text: $searchText)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
            }
            .padding(10)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
            .padding(.horizontal)

            if filteredProducts.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "shippingbox.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)

                    Text(allProducts.isEmpty ? "Belum ada produk. Tambahkan produk terlebih dahulu." : "Produk tidak ditemukan.")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredProducts) { product in
                            SalesProductCardView(product: product, quantity: selectedItems[product] ?? 0) { newQty in
                                if newQty == 0 {
                                    selectedItems.removeValue(forKey: product)
                                } else {
                                    selectedItems[product] = newQty
                                }
                            }
                        }
                    }
                    .padding()
                }
                .scrollDismissesKeyboard(.interactively)
            }

            if totalItems > 0 {
                Button {
                    showConfirmationSheet = true
                } label: {
                    HStack {
                        Label("\(totalItems) Item", systemImage: "basket.fill")
                        Spacer()
                        Text("Rp\(totalPrice.formattedWithSeparator())")
                    }
                    .font(.title3.bold())
                    .padding()
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Color.sakoGreen, in: .rect(cornerRadius: 16))
                    .foregroundStyle(.white)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
                .transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
            }
        }
        .frame(maxWidth: 860)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGroupedBackground))
        .frame(idealWidth: 700, maxWidth: 760, idealHeight: 640, maxHeight: 760)
        .contentSizedSheet()
        .animation(reduceMotion ? nil : .easeInOut, value: totalItems)
        .sheet(isPresented: $showConfirmationSheet) {
            ConfirmationSalesView(
                selectedDate: selectedDate,
                selectedItems: selectedItems,
                onSave: {
                    selectedItems = [:]
                    dismiss()
                }
            )
        }
    }
}
