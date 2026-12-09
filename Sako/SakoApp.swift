import SwiftUI
import SwiftData

@main
struct SakoApp: App {
    init() {
        // Start the widget data manager so shared defaults are ready for the widget.
        _ = WidgetDataManager.shared
    }

    let sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Products.self,
            ProductsOnSales.self,
            Sales.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            DestinationTabs()
        }
        .modelContainer(sharedModelContainer)
    }
}
