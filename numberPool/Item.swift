//
//  Item.swift
//  numberPool
//
//  Created by Kevin Zmijewski on 8/30/25.
//

import Foundation
import SwiftData

@Model
final class Item {
    // Stable identifier from Contacts to avoid duplicates
    var contactIdentifier: String
    // Display name for the contact
    var displayName: String
    // Store one or more phone numbers to keep it extendable
    var phoneNumbers: [String]
    // For sorting and bookkeeping
    var createdAt: Date

    init(contactIdentifier: String,
         displayName: String,
         phoneNumbers: [String],
         createdAt: Date = Date()) {
        self.contactIdentifier = contactIdentifier
        self.displayName = displayName
        self.phoneNumbers = phoneNumbers
        self.createdAt = createdAt
    }
}
