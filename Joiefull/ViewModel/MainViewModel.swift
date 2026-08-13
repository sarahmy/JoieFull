//
//  MainViewModel.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//
import Foundation
import Combine

@MainActor
final class MainViewModel: ObservableObject {
    
    @Published
    var selectedItem: ClothingItem?
    
    @Published
    var isShowingDetail = false
    
    
    // MARK: - iPhone
    
    func select(
        _ item: ClothingItem
    ) {
        selectedItem = item
        isShowingDetail = true
    }
    
    
    // MARK: - iPad
    
    func selectForTablet(
        _ item: ClothingItem
    ) {
        // Si l'utilisateur touche une seconde fois
        // l'article déjà sélectionné, on le désélectionne.
        
        if selectedItem?.id == item.id {
            selectedItem = nil
        } else {
            selectedItem = item
        }
    }
    
    
    // MARK: - Deselect
    
    func clearSelection() {
        selectedItem = nil
    }
    
    
    // MARK: - iPhone Navigation
    
    func closeDetail() {
        isShowingDetail = false
        selectedItem = nil
    }
}
