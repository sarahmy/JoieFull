//
//  UserInteractionModel.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//

import Foundation

struct UserInteraction: Codable, Equatable {
    
    var isFavorite: Bool = false
    var rating: Int = 0
    var comment: String = ""
    
    
    var hasSavedReview: Bool {
        
        let cleanedComment = comment.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        return rating > 0 || !cleanedComment.isEmpty
    }
}
