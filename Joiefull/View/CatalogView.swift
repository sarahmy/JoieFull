//
//  CatalogView.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//


import SwiftUI

struct CatalogView: View {
    
    @ObservedObject
    var viewModel: CatalogViewModel
    
    @ObservedObject
    var interactionStore: UserInteractionStore
    
    let selectedItemID: Int?
    
    let onSelect: (ClothingItem) -> Void
    
    
    var body: some View {
        
        Group {
            
            if viewModel.isLoading
                && viewModel.items.isEmpty {
                
                loadingView
                
            } else if let errorMessage =
                        viewModel.errorMessage,
                      viewModel.items.isEmpty {
                
                errorView(
                    message: errorMessage
                )
                
            } else if viewModel.hasNoSearchResult {
                
                emptySearchView
                
            } else {
                
                catalogContent
            }
        }
        .navigationTitle(
            "Joiefull"
        )
        .searchable(
            text: $viewModel.searchText,
            prompt: "Rechercher un vêtement"
        )
        .task {
            
            await viewModel.loadIfNeeded()
        }
        .refreshable {
            
            await viewModel.reload()
        }
    }
    
    
    // MARK: - Catalog
    
    private var catalogContent: some View {
        
        ScrollView {
            
            LazyVStack(
                alignment: .leading,
                spacing: 28
            ) {
                
                ForEach(
                    viewModel.availableCategories,
                    id: \.rawValue
                ) { category in
                    
                    categorySection(
                        category
                    )
                }
            }
            .padding(
                .vertical
            )
        }
    }
    
    
    // MARK: - Category
    
    private func categorySection(
        _ category: ClothingByCategory
    ) -> some View {
        
        VStack(
            alignment: .leading,
            spacing: 12
        ) {
            
            Text(
                category.displayName
            )
            .font(
                .title2.bold()
            )
            .padding(
                .horizontal
            )
            .accessibilityAddTraits(
                .isHeader
            )
            
            
            ScrollView(
                .horizontal,
                showsIndicators: false
            ) {
                
                LazyHStack(
                    alignment: .top,
                    spacing: 16
                ) {
                    
                    ForEach(
                        viewModel.items(
                            for: category
                        )
                    ) { item in
                        
                        ClothingCardView(
                            item: item,
                            isFavorite:
                                interactionStore
                                .isFavorite(
                                    item.id
                                ),
                            displayedLikes:
                                displayedLikes(
                                    for: item
                                ),
                            rating:
                                interactionStore
                                .rating(
                                    for: item.id
                                ),
                            isSelected:
                                selectedItemID
                                == item.id,
                            onTap: {
                                
                                onSelect(
                                    item
                                )
                            },
                            onFavorite: {
                                
                                interactionStore
                                    .toggleFavorite(
                                        for: item.id
                                    )
                            }
                        )
                    }
                }
                .padding(
                    .horizontal
                )
            }
        }
    }
    
    
    // MARK: - Likes
    
    private func displayedLikes(
        for item: ClothingItem
    ) -> Int {
        
        let isFavorite =
            interactionStore
                .isFavorite(
                    item.id
                )
        
        
        return item.likes
            + (isFavorite ? 1 : 0)
    }
    
    
    // MARK: - Loading
    
    private var loadingView: some View {
        
        VStack(
            spacing: 16
        ) {
            
            ProgressView()
            
            
            Text(
                "Chargement des articles…"
            )
            .foregroundStyle(
                .secondary
            )
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .accessibilityElement(
            children: .combine
        )
        .accessibilityLabel(
            "Chargement des articles"
        )
    }
    
    
    // MARK: - Error
    
    private func errorView(
        message: String
    ) -> some View {
        
        VStack(
            spacing: 16
        ) {
            
            Image(
                systemName:
                    "wifi.exclamationmark"
            )
            .font(
                .largeTitle
            )
            .foregroundStyle(
                .secondary
            )
            .accessibilityHidden(
                true
            )
            
            
            Text(
                "Impossible de charger les articles"
            )
            .font(
                .headline
            )
            
            
            Text(
                message
            )
            .foregroundStyle(
                .secondary
            )
            .multilineTextAlignment(
                .center
            )
            
            
            Button(
                "Réessayer"
            ) {
                
                Task {
                    
                    await viewModel.reload()
                }
            }
            .buttonStyle(
                .borderedProminent
            )
        }
        .padding()
    }
    
    
    // MARK: - Empty Search
    
    private var emptySearchView: some View {
        
        VStack(
            spacing: 16
        ) {
            
            Image(
                systemName:
                    "magnifyingglass"
            )
            .font(
                .largeTitle
            )
            .foregroundStyle(
                .secondary
            )
            .accessibilityHidden(
                true
            )
            
            
            Text(
                "Aucun résultat"
            )
            .font(
                .headline
            )
            
            
            Text(
                """
                Aucun vêtement ne correspond à \
                « \(viewModel.searchText) ».
                """
            )
            .foregroundStyle(
                .secondary
            )
            .multilineTextAlignment(
                .center
            )
        }
        .padding()
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .accessibilityElement(
            children: .combine
        )
    }
}
