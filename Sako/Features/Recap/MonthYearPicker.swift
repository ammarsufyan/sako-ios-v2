import SwiftUI

struct MonthYearPicker: UIViewControllerRepresentable {
    @Binding var selectedDate: Date

    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        controller.view.backgroundColor = .clear

        let picker = UIDatePicker()
        if #available(iOS 17.4, *) {
            picker.datePickerMode = .yearAndMonth
        } else {
            // Month-only wheels exist from iOS 17.4; the date wheel keeps the picker usable below that.
            picker.datePickerMode = .date
        }
        picker.preferredDatePickerStyle = .wheels
        picker.maximumDate = Date()
        picker.date = selectedDate
        picker.locale = Locale(identifier: "id_ID")
        picker.addTarget(context.coordinator, action: #selector(Coordinator.dateChanged(_:)), for: .valueChanged)

        context.coordinator.picker = picker

        controller.view.addSubview(picker)
        picker.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            picker.leadingAnchor.constraint(equalTo: controller.view.leadingAnchor),
            picker.trailingAnchor.constraint(equalTo: controller.view.trailingAnchor),
            picker.centerYAnchor.constraint(equalTo: controller.view.centerYAnchor)
        ])

        return controller
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        guard let picker = context.coordinator.picker, picker.date != selectedDate else { return }
        picker.date = selectedDate
    }

    func makeCoordinator() -> Coordinator {
        Coordinator($selectedDate)
    }

    class Coordinator: NSObject {
        var selectedDate: Binding<Date>
        weak var picker: UIDatePicker?

        init(_ selectedDate: Binding<Date>) {
            self.selectedDate = selectedDate
        }

        @objc func dateChanged(_ sender: UIDatePicker) {
            selectedDate.wrappedValue = sender.date
        }
    }
}
