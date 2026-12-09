import Foundation
import Testing
@testable import Sako

struct ProductValidatorTests {
    @Test func acceptsValidName() {
        #expect(ProductValidator.validateName("Nasi Goreng", existingProducts: []) == nil)
    }

    @Test func rejectsEmptyName() {
        #expect(ProductValidator.validateName("   ", existingProducts: []) == "Nama tidak boleh kosong")
    }

    @Test func rejectsNameStartingWithSpace() {
        #expect(ProductValidator.validateName(" Nasi", existingProducts: []) == "Nama tidak boleh diawali spasi")
    }

    @Test func rejectsNameLongerThan25Characters() {
        let longName = String(repeating: "a", count: 26)
        #expect(ProductValidator.validateName(longName, existingProducts: []) == "Nama melebihi 25 karakter")
    }

    @Test func rejectsNameWithoutLetters() {
        #expect(ProductValidator.validateName("123", existingProducts: []) == "Nama tidak valid")
    }

    @Test func rejectsDuplicateName() {
        let existing = [Products(name: "Nasi Goreng", price: 15_000)]
        #expect(ProductValidator.validateName("nasi goreng", existingProducts: existing) == "Nama produk sudah ada")
    }

    @Test func editedNameAllowsKeepingOriginalName() {
        let existing = [Products(name: "Nasi Goreng", price: 15_000)]
        #expect(ProductValidator.validateEditedName("Nasi Goreng", existingProducts: existing) == nil)
    }

    @Test func rejectsEmptyPrice() {
        #expect(ProductValidator.validatePrice("") == "Harga tidak boleh kosong")
    }

    @Test func rejectsPriceWithLeadingZero() {
        #expect(ProductValidator.validatePrice("0123") == "Harga tidak boleh dimulai dengan 0")
    }

    @Test func acceptsNumericPrice() {
        #expect(ProductValidator.validatePrice("15000") == nil)
    }
}

struct FormattingTests {
    @Test func groupsThousandsWithDots() {
        #expect(15_000.formattedWithSeparator() == "15.000")
        #expect(1_250_000.formattedWithSeparator() == "1.250.000")
        #expect(0.formattedWithSeparator() == "0")
    }
}

struct SalesModelTests {
    @Test func clampsNegativeProductPrice() {
        #expect(Products(name: "Teh", price: -5).price == 0)
    }

    @Test func clampsItemQuantityToOne() {
        let product = Products(name: "Teh", price: 5_000)
        #expect(ProductsOnSales(product: product, quantity: 0).quantity == 1)
    }

    @Test func totalPriceUsesPriceAtSale() {
        let product = Products(name: "Teh", price: 5_000)
        let sale = Sales(date: Date())
        sale.items.append(ProductsOnSales(product: product, quantity: 3, priceAtSale: 4_000))

        #expect(sale.totalPrice == 12_000)
    }

    @Test func productDetailsListsNameQuantityAndPrice() {
        let product = Products(name: "Teh", price: 5_000)
        let sale = Sales(date: Date())
        sale.items.append(ProductsOnSales(product: product, quantity: 2, priceAtSale: 5_000))

        let details = sale.productDetails
        #expect(details.contains("Teh"))
        #expect(details.contains("× 2"))
        #expect(details.contains("Rp"))
    }
}
