//
//  CatalogViewModel.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//

import Foundation
import Combine

@MainActor
final class CatalogViewModel: ObservableObject {
    
    @Published
    private(set) var items: [ClothingItem] = []
    
    
    @Published
    var searchText = ""
    
    
    @Published
    private(set) var isLoading = false
    
    
    @Published
    private(set) var errorMessage: String?
    
    
    private let apiService: any ClothingAPIServiceProtocol
    
    private var hasLoaded = false
    
    
    init(
        apiService: (any ClothingAPIServiceProtocol)? = nil
    ) {
        
        self.apiService =
            apiService ?? ClothingAPIService()
    }
    
    
    // MARK: - Loading
    
    func loadIfNeeded() async {
        
        guard !hasLoaded else {
            return
        }
        
        await loadClothes()
    }
    
    
    func loadClothes() async {
        
        guard !isLoading else {
            return
        }
        
        
        isLoading = true
        errorMessage = nil
        
        
        defer {
            isLoading = false
        }
        
        
        do {
            
            items = try await apiService.fetchClothes()
            
            hasLoaded = true
            
        } catch {
            
            errorMessage = error.localizedDescription
        }
    }
    
    
    func reload() async {
        
        await loadClothes()
    }
    
    
    // MARK: - Search
    
    var filteredItems: [ClothingItem] {
        
        let cleanedSearch =
            searchText.trimmingCharacters(
                in: CharacterSet.whitespacesAndNewlines
            )
        
        
        guard !cleanedSearch.isEmpty else {
            return items
        }
        
        
        return items.filter { item in
            
            item.name.localizedCaseInsensitiveContains(
                cleanedSearch
            )
            
            ||
            
            item.category.displayName
                .localizedCaseInsensitiveContains(
                    cleanedSearch
                )
        }
    }
    
    
    var hasNoSearchResult: Bool {
        
        !searchText
            .trimmingCharacters(
                in: CharacterSet.whitespacesAndNewlines
            )
            .isEmpty
        
        && filteredItems.isEmpty
    }
    
    
    // MARK: - Categories
    
    func items(
        for category: ClothingByCategory
    ) -> [ClothingItem] {
        
        filteredItems.filter { item in
            item.category == category
        }
    }
    
    
    var availableCategories: [ClothingByCategory] {
        
        ClothingByCategory.allCases.filter { category in
            
            !items(
                for: category
            ).isEmpty
        }
    }
}
