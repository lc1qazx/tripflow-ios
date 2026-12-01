import SwiftUI

struct ProfileView: View {
    @Binding var trip: Trip
    @Binding var profile: PaymentProfile
    let trips: [Trip]
    @State private var addingFriend = false

    private var friends: [Friend] {
        let current = trip.travelers.dropFirst()
        let savedIDs = Set(profile.friends.map(\.id))
        return (profile.friends + current.filter { !savedIDs.contains($0.id) }.map { Friend(traveler: $0) })
            .sorted { $0.traveler.name.localizedStandardCompare($1.traveler.name) == .orderedAscending }
    }

    var body: some View {
        List {
            Section {
                Label(trip.travelers.first?.name ?? "You", systemImage: "person.crop.circle.fill")
                    .font(.title2.bold())
            }
            Section("Friends") {
                Button("Add friend", systemImage: "person.badge.plus") { addingFriend = true }
                ForEach(friends) { friend in
                    NavigationLink {
                        FriendEditor(friend: friend, isNew: false) { profile.save($0) }
                    } label: {
                        Text(friend.traveler.name)
                    }
                    if !trip.travelers.contains(where: { $0.id == friend.id }) {
                        Button("Add \(friend.traveler.name) to this trip") {
                            trip.travelers.append(friend.traveler)
                        }
                        .font(.subheadline)
                    }
                }
            }
            Section("Payments") {
                NavigationLink {
                    PaymentSettingsView(initial: profile) { profile = $0 }
                } label: {
                    LabeledContent("Payment methods", value: profile.preferredMethod.rawValue)
                }
                NavigationLink {
                    PaymentHistoryView(trips: trips)
                } label: {
                    Label("Payment history", systemImage: "clock.arrow.circlepath")
                }
            }
        }
        .navigationTitle("Profile")
        .sheet(isPresented: $addingFriend) {
            NavigationStack {
                FriendEditor(friend: Friend(traveler: Traveler(name: "")), isNew: true) {
                    profile.save($0)
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { addingFriend = false }
                    }
                }
            }
        }
    }
}

private struct FriendEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State var friend: Friend
    let isNew: Bool
    let save: (Friend) -> Void

    private var name: String { friend.traveler.name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        Form {
            if isNew { TextField("Friend’s name", text: $friend.traveler.name) }
            PaymentContactFields(contact: $friend.contact)
        }
        .navigationTitle(isNew ? "Add friend" : friend.traveler.name)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    friend.traveler.name = name
                    save(friend)
                    dismiss()
                }
                .disabled(name.isEmpty || !friend.contact.isValid)
            }
        }
    }
}
