import SwiftUI

struct TravelerPicker: View {
    let title: String
    let travelers: [Traveler]
    @Binding var selection: [UUID]

    var body: some View {
        List(travelers) { traveler in
            let isSelected = selection.contains(traveler.id)
            Button {
                if isSelected { selection.removeAll { $0 == traveler.id } }
                else { selection.append(traveler.id) }
            } label: {
                Label(traveler.name, systemImage: isSelected ? "checkmark.circle.fill" : "circle")
            }
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
        .navigationTitle(title)
    }
}
