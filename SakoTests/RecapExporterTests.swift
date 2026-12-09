import Foundation
import SwiftUI
import Testing
@testable import Sako

@MainActor
struct RecapExporterTests {
    @Test func rendersContentAsPDF() throws {
        let content = VStack {
            Text("Rekapan")
            Text("Desember 2026")
        }
        .frame(width: 300, height: 200)

        let data = try #require(RecapExporter.makePDF(content: content))

        #expect(data.prefix(4) == Data("%PDF".utf8))
        #expect(data.count > 1_000)
    }
}
