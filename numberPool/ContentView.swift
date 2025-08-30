//
//  ContentView.swift
//  numberPool
//
//  Created by Kevin Zmijewski on 8/30/25.
//

import SwiftUI
import SwiftData
import Contacts

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    // New default sort: most recent first
    @Query(sort: \Item.createdAt, order: .reverse) private var items: [Item]

    @State private var showingContactPicker = false
    @State private var contactsAuthorizationDenied = false
    @State private var isOn = false

    var body: some View {
        ZStack {

            NavigationSplitView {
                List {
                    ForEach(items) { item in
                        NavigationLink {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(item.displayName)
                                    .font(.title2)
                                    .bold()
                                if let first = item.phoneNumbers.first, !first.isEmpty {
                                    Text(first)
                                        .font(.body)
                                        .foregroundStyle(.secondary)
                                }
                                if item.phoneNumbers.count > 1 {
                                    ForEach(item.phoneNumbers.dropFirst(), id: \.self) { number in
                                        Text(number)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Text(item.createdAt, format: Date.FormatStyle(date: .abbreviated, time: .shortened))
                                    .font(.footnote)
                                    .foregroundStyle(.tertiary)
                            }
                            .padding()
                        } label: {
                            VStack(alignment: .leading) {
                                Text(item.displayName)
                                if let first = item.phoneNumbers.first, !first.isEmpty {
                                    Text(first)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete(perform: deleteItems)
                }
                .scrollContentBackground(.hidden)
                .background(
                    LinearGradient(
                        colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                )
                .navigationTitle("Number Pool")

                .alert("Contacts Access Needed",
                       isPresented: $contactsAuthorizationDenied,
                       actions: {
                           Button("OK", role: .cancel) { }
                       }, message: {
                           Text("Please allow Contacts access in Settings to pick a contact.")
                       })
                .toolbar {
                    // Leading toggle switch in the navigation bar
                    ToolbarItem(placement: .navigationBarLeading) {
                        Toggle("", isOn: $isOn)
                            .labelsHidden()
                            .toggleStyle(.switch)
                            .tint(.blue)
                            .accessibilityIdentifier("navToggleSwitch")
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        EditButton()
                    }
                    ToolbarItem {
                        Button {
                            presentContactPicker()
                        } label: {
                            Label("Add Contact", systemImage: "plus")
                        }
                        .accessibilityIdentifier("addContactButton")
                    }
                }
                // Present the contacts picker
                .sheet(isPresented: $showingContactPicker) {
                    ContactPicker { contact in
                        handleSelected(contact: contact)
                    }
                }
            } detail: {
                Text("Select a contact")
            }
        }
    }

    private func presentContactPicker() {
        let status = CNContactStore.authorizationStatus(for: .contacts)
        switch status {
        case .authorized:
            showingContactPicker = true
        case .notDetermined:
            CNContactStore().requestAccess(for: .contacts) { granted, _ in
                DispatchQueue.main.async {
                    if granted {
                        showingContactPicker = true
                    } else {
                        contactsAuthorizationDenied = true
                    }
                }
            }
        case .denied, .restricted:
            contactsAuthorizationDenied = true
        default:
            contactsAuthorizationDenied = true
        }
    }

    private func handleSelected(contact: CNContact) {
        // Extract display name
        let name = CNContactFormatter.string(from: contact, style: .fullName) ?? "Unnamed"
        // Extract phone numbers (as dialable strings)
        let numbers: [String] = contact.phoneNumbers
            .map { $0.value.stringValue }
            .map { normalizedPhoneString($0) }
            .filter { !$0.isEmpty }

        guard !numbers.isEmpty else { return }

        // De-duplicate by contactIdentifier; update if already present
        if let existing = items.first(where: { $0.contactIdentifier == contact.identifier }) {
            existing.displayName = name
            existing.phoneNumbers = numbers
            existing.createdAt = Date()
        } else {
            let newItem = Item(
                contactIdentifier: contact.identifier,
                displayName: name,
                phoneNumbers: numbers
            )
            modelContext.insert(newItem)
        }
    }

    private func normalizedPhoneString(_ s: String) -> String {
        // Basic normalization: keep digits and '+'
        let allowed = CharacterSet(charactersIn: "+0123456789")
        return s.unicodeScalars.filter { allowed.contains($0) }.map(String.init).joined()
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
