import SwiftUI
import SwiftData

struct ProductCardView: View {
    @Query private var products: [Products]

    @Bindable var product: Products

    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var isExpanded = false
    @State private var editedName: String = ""
    @State private var priceInput: String = ""
    @State private var formattedPrice: String = ""
    @State private var nameError: String?
    @State private var priceError: String?
    @State private var saveErrorMessage = ""
    @State private var showSaveError = false

    private var canSave: Bool {
        nameError == nil && priceError == nil
    }

    private var hasChanges: Bool {
        let trimmedName = editedName.trimmingCharacters(in: .whitespacesAndNewlines)
        let originalName = product.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let originalPrice = String(product.price)
        return trimmedName != originalName || priceInput != originalPrice
    }

    private var expandAnimation: Animation? {
        reduceMotion ? nil : .easeInOut(duration: 0.4)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(product.name)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(product.price.formatPrice())
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    withAnimation(expandAnimation) {
                        isExpanded.toggle()
                        editedName = product.name
                        priceInput = String(product.price)
                        formattedPrice = product.price.formattedWithSeparator()
                        nameError = nil
                        priceError = nil
                    }
                } label: {
                    Text("Ubah")
                        .font(.body)
                        .foregroundStyle(.blue)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(.rect)
                }
            }
            .padding(16)

            if isExpanded {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nama Produk")
                            .font(.caption)
                            .foregroundStyle(.primary)

                        TextField("Masukkan nama produk", text: $editedName)
                            .autocorrectionDisabled()
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: editedName) {
                                validateName()
                            }

                        if let error = nameError {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(Color.sakoDangerText)
                        }

                        Text("Maksimal 25 karakter")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Harga Produk")
                            .font(.caption)
                            .foregroundStyle(.primary)

                        TextField("Masukkan harga", text: $formattedPrice)
                            .autocorrectionDisabled()
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: formattedPrice) { _, newValue in
                                let filtered = newValue.filter { $0.isNumber }
                                priceInput = filtered

                                if let number = Int(filtered), !filtered.isEmpty {
                                    formattedPrice = number.formattedWithSeparator()
                                } else {
                                    formattedPrice = filtered
                                }

                                _ = validatePrice()
                            }

                        if let error = priceError {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(Color.sakoDangerText)
                        }

                        Text("Hanya angka")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 12) {
                        Button {
                            withAnimation(expandAnimation) {
                                isExpanded = false
                            }
                        } label: {
                            Text("Batal")
                                .font(.headline)
                                .foregroundStyle(.blue)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
                        }

                        Button {
                            if validateName() && validatePrice() {
                                saveChanges()
                            }
                        } label: {
                            Text("Simpan")
                                .font(.headline)
                                .foregroundStyle(canSave ? Color.white : Color.secondary)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(canSave ? Color.sakoGreen : Color(.systemFill), in: .rect(cornerRadius: 12))
                        }
                        .disabled(!hasChanges || !canSave)
                    }
                }
                .padding(16)
                .background(Color(.tertiarySystemGroupedBackground))
                .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .animation(expandAnimation, value: isExpanded)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(.rect(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(.separator), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        .padding(.horizontal, 4)
        .padding(.vertical, 3)
        .alert("Gagal Menyimpan", isPresented: $showSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage)
        }
    }

    @discardableResult
    private func validateName() -> Bool {
        nameError = ProductValidator.validateEditedName(editedName, existingProducts: products)
        return nameError == nil
    }

    @discardableResult
    private func validatePrice() -> Bool {
        priceError = ProductValidator.validatePrice(priceInput)
        return priceError == nil
    }

    private func saveChanges() {
        let oldName = product.name
        let oldPrice = product.price

        product.name = editedName.trimmingCharacters(in: .whitespacesAndNewlines)
        product.price = Int(priceInput) ?? 0

        do {
            try context.save()
            withAnimation(expandAnimation) {
                isExpanded = false
            }
        } catch {
            product.name = oldName
            product.price = oldPrice
            saveErrorMessage = error.localizedDescription
            showSaveError = true
        }
    }
}
