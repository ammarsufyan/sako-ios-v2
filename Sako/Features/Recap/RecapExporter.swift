import SwiftUI
import UIKit
import LinkPresentation

// Renders the recap view into a PDF without going through a screenshot of the live screen.
@MainActor
enum RecapExporter {
    static func makePDF<Content: View>(content: Content, scale: CGFloat = 2) -> Data? {
        let renderer = ImageRenderer(content: content)
        renderer.scale = scale

        guard let image = renderer.uiImage else { return nil }
        return PDFGenerator.generatePDF(from: image, title: "Rekapan")
    }
}

struct PDFGenerator {
    static func generatePDF(from image: UIImage, title: String) -> Data? {
        guard image.size.width > 0, image.size.height > 0 else { return nil }

        let bounds = CGRect(origin: .zero, size: image.size)
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextTitle as String: title]

        let renderer = UIGraphicsPDFRenderer(bounds: bounds, format: format)
        return renderer.pdfData { context in
            context.beginPage()
            image.draw(in: bounds)
        }
    }
}

// Struct untuk menampilkan share sheet
struct PDFShareSheet: UIViewControllerRepresentable {
    var pdf: Data
    var subject: String

    func makeUIViewController(context: Context) -> UIActivityViewController {
        // Buat file temporary dengan nama simpel
        let safeSubject = subject.replacingOccurrences(of: "/", with: "-")
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(safeSubject).pdf")

        guard (try? pdf.write(to: tempURL, options: .atomic)) != nil else {
            return UIActivityViewController(activityItems: [pdf], applicationActivities: nil)
        }

        // Buat preview data untuk PDF
        let previewProvider = PreviewItem(url: tempURL, title: subject)

        // Buat activity controller dengan hanya satu item
        return UIActivityViewController(
            activityItems: [previewProvider],
            applicationActivities: nil
        )
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}

    // Inner class untuk menyediakan preview untuk PDF
    class PreviewItem: NSObject, UIActivityItemSource {
        let url: URL
        let title: String

        init(url: URL, title: String) {
            self.url = url
            self.title = title
            super.init()
        }

        func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any {
            return url
        }

        func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
            return url
        }

        func activityViewControllerLinkMetadata(_ activityViewController: UIActivityViewController) -> LPLinkMetadata? {
            let metadata = LPLinkMetadata()
            metadata.originalURL = url
            metadata.url = url
            metadata.title = title
            return metadata
        }
    }
}

// Loading Overlay
struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Rectangle()
                .fill(.black.opacity(0.3))
                .ignoresSafeArea()

            VStack(spacing: 12) {
                ProgressView()
                    .controlSize(.large)
                Text("Menyiapkan dokumen...")
                    .font(.headline)
                    .foregroundStyle(.primary)
            }
            .padding(30)
            .background(.regularMaterial, in: .rect(cornerRadius: 12))
        }
    }
}
