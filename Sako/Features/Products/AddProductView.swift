import SwiftUI
import SwiftData

struct AddProductView: View {
    @Query private var products: [Products]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var name: String = ""
    @State private var priceInput: String = ""
    @State private var formattedPrice: String = ""
    @State private var priceError: String?
    @State private var nameError: String?
    @State private var saveErrorMessage = ""
    @State private var showSaveError = false

    private var canSave: Bool {
        !name.isEmpty && !priceInput.isEmpty && nameError == nil && priceError == nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Button("Batal") {
                    dismiss()
                }
                .foregroundStyle(.blue)
                .frame(minHeight: 44)

                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            Text("Tambah Produk")
                .font(.title.bold())
                .padding(.horizontal, 20)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    nameSection
                    priceSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 4)
            }
            .scrollDismissesKeyboard(.interactively)

            saveButton
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: 620)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGroupedBackground))
        .presentationDragIndicator(.visible)
        .alert("Gagal Menyimpan", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage)
        }
    }

    // MARK: - Fields

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Nama Produk")
                .font(.subheadline.weight(.semibold))

            TextField("Contoh: Nasi Goreng", text: $name)
                .autocorrectionDisabled()
                .textFieldStyle(.plain)
                .padding(.horizontal, 16)
                .frame(minHeight: 52)
                .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(nameError == nil ? Color(.separator) : Color.sakoDangerText, lineWidth: 1)
                }
                .onChange(of: name) {
                    validateName()
                }

            helperRow(
                text: nameError ?? "Maksimal 25 karakter",
                isError: nameError != nil,
                counter: name.isEmpty ? nil : "\(name.count)/25"
            )
        }
    }

    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Harga")
                .font(.subheadline.weight(.semibold))

            HStack(spacing: 8) {
                Text("Rp")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)

                TextField("15.000", text: $formattedPrice)
                    .autocorrectionDisabled()
                    .keyboardType(.numberPad)
                    .textFieldStyle(.plain)
                    .onChange(of: formattedPrice) { _, newValue in
                        let filtered = newValue.filter { $0.isNumber }

                        priceInput = filtered

                        if let number = Int(filtered) {
                            formattedPrice = number.formattedWithSeparator()
                        } else {
                            formattedPrice = filtered
                        }

                        validatePrice()
                    }
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 52)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(priceError == nil ? Color(.separator) : Color.sakoDangerText, lineWidth: 1)
            }

            helperRow(
                text: priceError ?? "Hanya angka",
                isError: priceError != nil
            )
        }
    }

    private func helperRow(text: String, isError: Bool, counter: String? = nil) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text)
                .foregroundStyle(isError ? Color.sakoDangerText : Color.secondary)

            Spacer(minLength: 8)

            if let counter {
                Text(counter)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
        }
        .font(.caption)
        .padding(.horizontal, 4)
    }

    private var saveButton: some View {
        Button {
            if validateName() {
                simpanProduk()
            }
        } label: {
            Text("Simpan")
                .font(.headline)
                .foregroundStyle(canSave ? Color.white : Color.secondary)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(canSave ? Color.sakoGreen : Color(.systemFill), in: .rect(cornerRadius: 12))
        }
        .disabled(!canSave)
    }

    // MARK: - Validation

    @discardableResult
    private func validateName() -> Bool {
        nameError = ProductValidator.validateName(name, existingProducts: products)
        return nameError == nil
    }

    @discardableResult
    private func validatePrice() -> Bool {
        priceError = ProductValidator.validatePrice(priceInput)
        return priceError == nil
    }

    private func simpanProduk() {
        guard validateName() else { return }

        guard let harga = Int(priceInput) else { return }

        let newProduct = Products(name: name, price: harga)
        context.insert(newProduct)

        do {
            try context.save()
            dismiss()
        } catch {
            context.rollback()
            saveErrorMessage = error.localizedDescription
            showSaveError = true
        }
    }
}

#Preview {
    AddProductView()
        .modelContainer(for: [Products.self, ProductsOnSales.self, Sales.self], inMemory: true)
}
