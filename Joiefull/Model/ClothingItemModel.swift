//
//  ClothingItem.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 06/08/2026.
//

import Foundation

struct ClothingItem: Codable, Identifiable {
    
    let id: Int
    let picture: ClothingPicture
    let name: String
    let category: ClothingByCategory
    let likes: Int
    let price: Double
    let originalPrice: Double
    
    
    enum CodingKeys: String, CodingKey {
        case id
        case picture
        case name
        case category
        case likes
        case price
        
        case originalPrice = "original_price"
    }
    
    
    var hasDiscount: Bool {
        originalPrice > price
    }
    
    
    var formattedPrice: String {
        price.formatted(
            .currency(code: "EUR")
        )
    }
    
    
    var formattedOriginalPrice: String {
        originalPrice.formatted(
            .currency(code: "EUR")
        )
    }
    
    
    var detailDescription: String {
        """
        Découvrez \(name), une pièce de la catégorie \
        \(category.displayName.lowercased()) proposée par Joiefull.
        """
    }
}
