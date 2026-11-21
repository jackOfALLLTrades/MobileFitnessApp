//
//  WorkoutNumberField.swift
//  MobileFitnessApp
//
//  Created by Brooks Coleman on 11/21/26.
//

import SwiftUI
import UIKit

struct WorkoutNumberField: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var text: String
    let keyboard: UIKeyboardType

    @ViewBuilder
    var body: some View {
        let field = SystemWorkoutNumberField(text: $text, keyboard: keyboard)
            .frame(minHeight: 32)

        if colorScheme == .dark {
            field
                .textFieldStyle(.plain)
                .padding(.horizontal, 6)
                .padding(.vertical, 6)
                .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
        } else {
            field
                .padding(.horizontal, 6)
                .background(Color(uiColor: .tertiarySystemFill), in: RoundedRectangle(cornerRadius: 6))
        }
    }
}

/// Uses the system numeric keyboard while supporting replacement entry and dismissal.
private struct SystemWorkoutNumberField: UIViewRepresentable {
    @Binding var text: String
    let keyboard: UIKeyboardType

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.placeholder = "—"
        field.textAlignment = .center
        field.keyboardType = keyboard
        field.font = .preferredFont(forTextStyle: .body)
        field.adjustsFontForContentSizeCategory = true
        field.textColor = .label
        field.delegate = context.coordinator
        field.addTarget(context.coordinator, action: #selector(Coordinator.changed(_:)), for: .editingChanged)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        context.coordinator.text = $text
        if field.text != text { field.text = text }
        field.tintColor = .label
        field.accessibilityLabel = keyboard == .decimalPad ? "Weight" : "Reps or seconds"
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var text: Binding<String>
        init(text: Binding<String>) { self.text = text }

        @objc func changed(_ field: UITextField) { text.wrappedValue = field.text ?? "" }

        func textFieldDidBeginEditing(_ field: UITextField) {
            // Select after UIKit has positioned the caret for the initiating tap.
            DispatchQueue.main.async { [weak field] in
                guard let field, field.isFirstResponder else { return }
                field.selectAll(nil)
            }
        }
    }
}
