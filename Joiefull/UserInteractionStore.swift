//
//  FileUserInteractionStore.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//
import Foundation
import Combine

final class UserInteractionStore: ObservableObject {
    
    @Published
    private(set) var interactions: [String: UserInteraction] = [:]
    
    
    private let userDefaults: UserDefaults
    
    private let storageKey = "joiefull_user_interactions"
    
    
    init(
        userDefaults: UserDefaults = .standard
    ) {
        
        self.userDefaults = userDefaults
        
        load()
    }
    
    
    // MARK: - Read
    
    func interaction(
        for itemID: Int
    ) -> UserInteraction {
        
        interactions[String(itemID)]
        ?? UserInteraction()
    }
    
    
    func isFavorite(
        _ itemID: Int
    ) -> Bool {
        
        interaction(
            for: itemID
        ).isFavorite
    }
    
    
    func rating(
        for itemID: Int
    ) -> Int {
        
        interaction(
            for: itemID
        ).rating
    }
    
    
    func comment(
        for itemID: Int
    ) -> String {
        
        interaction(
            for: itemID
        ).comment
    }
    
    
    // MARK: - Favorite
    
    func toggleFavorite(
        for itemID: Int
    ) {
        
        var interaction = interaction(
            for: itemID
        )
        
        interaction.isFavorite.toggle()
        
        save(
            interaction,
            for: itemID
        )
    }
    
    
    // MARK: - Review
    
    func saveReview(
        for itemID: Int,
        rating: Int,
        comment: String
    ) {
        
        var interaction = interaction(
            for: itemID
        )
        
        
        interaction.rating = min(
            max(rating, 0),
            5
        )
        
        
        interaction.comment =
            comment.trimmingCharacters(
                in: .whitespacesAndNewlines
            )
        
        
        save(
            interaction,
            for: itemID
        )
    }
    
    
    // MARK: - Save
    
    private func save(
        _ interaction: UserInteraction,
        for itemID: Int
    ) {
        
        interactions[String(itemID)] =
            interaction
        
        persist()
    }
    
    
    // MARK: - Persistence
    
    private func persist() {
        
        do {
            
            let data = try JSONEncoder().encode(
                interactions
            )
            
            
            userDefaults.set(
                data,
                forKey: storageKey
            )
            
        } catch {
            
            print(
                "Erreur sauvegarde UserInteractionStore :",
                error
            )
        }
    }
    
    
    // MARK: - Load
    
    private func load() {
        
        guard
            let data = userDefaults.data(
                forKey: storageKey
            )
        else {
            return
        }
        
        
        do {
            
            interactions = try JSONDecoder().decode(
                [String: UserInteraction].self,
                from: data
            )
            
        } catch {
            
            print(
                "Erreur chargement UserInteractionStore :",
                error
            )
        }
    }
}
