import SwiftUI
import SwiftData

struct ProductListView: View {
    @Query private var products: [Products]

    @State private var showTambahProduk = false
    @State private var searchText = ""

    private var filteredProducts: [Products] {
        searchText.isEmpty ? products : products.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Spacer()

                Button {
                    showTambahProduk = true
                } label: {
                    Label("Tambah", systemImage: "plus")
                        .frame(minHeight: 44)
                }
                .foregroundStyle(.blue)
            }
            .padding(.horizontal)
            .padding(.top, 8)

            VStack(alignment: .leading, spacing: 12) {
                Text("Kelola Produk")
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
            }

            if filteredProducts.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "shippingbox.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)

                    Text("Belum ada produk")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredProducts) { product in
                            ProductCardView(product: product)
                        }
                    }
                    .padding()
                }
            }
        }
        .frame(maxWidth: 860)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showTambahProduk) {
            AddProductView()
                .presentationDetents([.large])
        }
    }
}

// MARK: - Preview
#Preview {
    ProductListView()
        .modelContainer(for: [Products.self, ProductsOnSales.self, Sales.self], inMemory: true)
}
