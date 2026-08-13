//
//  ClothingDetailViewModel.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//
import Foundation
import Combine

@MainActor
final class ClothingDetailViewModel: ObservableObject {
    
    let item: ClothingItem
    
    
    @Published
    var rating: Int
    
    
    @Published
    var comment: String
    
    
    @Published
    private(set) var isFavorite: Bool
    
    
    @Published
    private(set) var isEditingReview: Bool
    
    
    @Published
    private(set) var confirmationMessage: String?
    
    
    private let interactionStore: UserInteractionStore
    
    
    init(
        item: ClothingItem,
        interactionStore: UserInteractionStore
    ) {
        
        self.item = item
        
        self.interactionStore = interactionStore
        
        
        let savedInteraction =
            interactionStore.interaction(
                for: item.id
            )
        
        
        self.rating =
            savedInteraction.rating
        
        
        self.comment =
            savedInteraction.comment
        
        
        self.isFavorite =
            savedInteraction.isFavorite
        
        
        self.isEditingReview =
            !savedInteraction.hasSavedReview
    }
    
    
    // MARK: - Favorite
    
    var displayedLikes: Int {
        
        item.likes
        + (isFavorite ? 1 : 0)
    }
    
    
    func toggleFavorite() {
        
        interactionStore.toggleFavorite(
            for: item.id
        )
        
        
        isFavorite =
            interactionStore.isFavorite(
                item.id
            )
    }
    
    
    // MARK: - Rating
    
    func setRating(
        _ value: Int
    ) {
        
        rating = min(
            max(value, 0),
            5
        )
        
        
        confirmationMessage = nil
    }
    
    
    func increaseRating() {
        
        setRating(
            rating + 1
        )
    }
    
    
    func decreaseRating() {
        
        setRating(
            rating - 1
        )
    }
    
    
    // MARK: - Comment
    
    var cleanedComment: String {
        
        comment.trimmingCharacters(
            in: CharacterSet.whitespacesAndNewlines
        )
    }
    
    
    // MARK: - Review
    
    var canSaveReview: Bool {
        
        rating > 0
        || !cleanedComment.isEmpty
    }
    
    
    var hasSavedReview: Bool {
        
        interactionStore
            .interaction(
                for: item.id
            )
            .hasSavedReview
    }
    
    
    func saveReview() {
        
        guard canSaveReview else {
            return
        }
        
        
        interactionStore.saveReview(
            for: item.id,
            rating: rating,
            comment: comment
        )
        
        
        rating =
            interactionStore.rating(
                for: item.id
            )
        
        
        comment =
            interactionStore.comment(
                for: item.id
            )
        
        
        isEditingReview = false
        
        
        confirmationMessage =
            "Votre avis a été enregistré."
    }
    
    
    func startEditingReview() {
        
        let savedInteraction =
            interactionStore.interaction(
                for: item.id
            )
        
        
        rating =
            savedInteraction.rating
        
        
        comment =
            savedInteraction.comment
        
        
        confirmationMessage = nil
        
        
        isEditingReview = true
    }
    
    
    func cancelEditingReview() {
        
        let savedInteraction =
            interactionStore.interaction(
                for: item.id
            )
        
        
        rating =
            savedInteraction.rating
        
        
        comment =
            savedInteraction.comment
        
        
        confirmationMessage = nil
        
        
        isEditingReview =
            !savedInteraction.hasSavedReview
    }
    
    
    // MARK: - Share
    
    var shareText: String {
        
        var text =
            """
            Découvrez \(item.name) sur Joiefull. \
            Prix : \(item.formattedPrice).
            """
        
        
        if rating > 0 {
            
            text +=
                " Ma note : \(rating) sur 5."
        }
        
        
        if !cleanedComment.isEmpty {
            
            text +=
                " \(cleanedComment)"
        }
        
        
        return text
    }
}
