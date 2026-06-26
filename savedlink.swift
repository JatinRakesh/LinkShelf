//
//  savedlink.swift
//  MyApp
//
//  Created by Jatin Rakesh on 26/6/26.
//

import Foundation

struct SavedLink: Identifiable, Codable, Equatable {
    var id = UUID()
    var urlString: String
    var note: String

    init(urlString: String = "", note: String = "") {
        self.urlString = urlString
        self.note = note
    }
}
