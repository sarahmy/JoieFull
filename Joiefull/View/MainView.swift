//
//  MainView.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//


import SwiftUI

struct MainView: View {
    
    @Environment(\.horizontalSizeClass)
    private var horizontalSizeClass
    
    
    @StateObject
    private var mainViewModel = MainViewModel()
    
    
    @StateObject
    private var catalogViewModel = CatalogViewModel()
    
    
    @StateObject
    private var interactionStore = UserInteractionStore()
    
    
    var body: some View {
        
        Group {
            
            if horizontalSizeClass == .regular {
                
                iPadLayout
                
            } else {
                
                iPhoneLayout
            }
        }
    }
    
    
    // MARK: - iPhone
    
    private var iPhoneLayout: some View {
        
        NavigationStack {
            
            CatalogView(
                viewModel: catalogViewModel,
                interactionStore: interactionStore,
                selectedItemID: nil
            ) { item in
                
                mainViewModel.select(item)
            }
            .navigationDestination(
                isPresented:
                    $mainViewModel.isShowingDetail
            ) {
                
                if let item =
                    mainViewModel.selectedItem {
                    
                    ClothingDetailView(
                        item: item,
                        interactionStore:
                            interactionStore
                    )
                    .id(item.id)
                }
            }
        }
    }
    
    
    // MARK: - iPad
    
    private var iPadLayout: some View {
        
        GeometryReader { geometry in
            
            HStack(spacing: 0) {
                
                // MARK: Catalogue
                
                NavigationStack {
                    
                    CatalogView(
                        viewModel:
                            catalogViewModel,
                        interactionStore:
                            interactionStore,
                        selectedItemID:
                            mainViewModel
                                .selectedItem?
                                .id
                    ) { item in
                        
                        withAnimation(
                            .easeInOut(
                                duration: 0.25
                            )
                        ) {
                            
                            mainViewModel
                                .selectForTablet(
                                    item
                                )
                        }
                    }
                }
                .frame(
                    width:
                        catalogWidth(
                            totalWidth:
                                geometry
                                    .size
                                    .width
                        )
                )
                
                
                // MARK: Detail
                
                if let item =
                    mainViewModel.selectedItem {
                    
                    Divider()
                    
                    
                    NavigationStack {
                        
                        ClothingDetailView(
                            item: item,
                            interactionStore:
                                interactionStore,
                            onClose: {
                                
                                withAnimation(
                                    .easeInOut(
                                        duration: 0.25
                                    )
                                ) {
                                    
                                    mainViewModel
                                        .clearSelection()
                                }
                            }
                        )
                        .id(item.id)
                    }
                    .frame(
                        width:
                            detailWidth(
                                totalWidth:
                                    geometry
                                        .size
                                        .width
                            )
                    )
                    .transition(
                        .move(
                            edge: .trailing
                        )
                        .combined(
                            with: .opacity
                        )
                    )
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity,
                alignment: .leading
            )
        }
    }
    
    
    // MARK: - Widths
    
    private func catalogWidth(
        totalWidth: CGFloat
    ) -> CGFloat {
        
        if mainViewModel.selectedItem == nil {
            
            // Aucun article sélectionné :
            // le catalogue occupe toute la largeur.
            
            return totalWidth
            
        } else {
            
            // Un article est sélectionné :
            // le catalogue se réduit.
            
            return totalWidth * 0.65
        }
    }
    
    
    private func detailWidth(
        totalWidth: CGFloat
    ) -> CGFloat {
        
        return totalWidth * 0.35
    }
}
