//
//  ClothingByCategory.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 06/08/2026.
//

import Foundation

enum ClothingByCategory: String, Codable, CaseIterable, Equatable {
    
    case tops = "TOPS"
    case bottoms = "BOTTOMS"
    case accessories = "ACCESSORIES"
    case shoes = "SHOES"
    
    
    var displayName: String {
        switch self {
            
        case .tops:
            return "Hauts"
            
        case .bottoms:
            return "Bas"
            
        case .accessories:
            return "Sacs"
            
        case .shoes:
            return "Chaussures"
        }
    }
}
