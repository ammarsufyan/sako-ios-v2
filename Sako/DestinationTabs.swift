import SwiftUI

struct DestinationTabs: View {
    var body: some View {
        // `Tab` requires iOS 18, so tabItem keeps the tab bar available on iOS 17.
        TabView {
            RecapView()
                .tabItem {
                    Label("Rekapan", systemImage: "chart.bar.xaxis")
                }

            SalesListView()
                .tabItem {
                    Label("Penjualan", systemImage: "cart.fill")
                }

            ProductListView()
                .tabItem {
                    Label("Produk", systemImage: "shippingbox.fill")
                }
        }
    }
}
