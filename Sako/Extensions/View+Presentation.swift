import SwiftUI

extension View {
    /// Sizes a sheet to its content on iOS 18 and later.
    /// iOS 17 keeps the system's default sheet size.
    @ViewBuilder
    func contentSizedSheet() -> some View {
        if #available(iOS 18.0, *) {
            presentationSizing(.fitted)
        } else {
            self
        }
    }
}
