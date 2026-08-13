//
//  ClothingCardView.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//


import SwiftUI

struct ClothingCardView: View {
    
    let item: ClothingItem
    let isFavorite: Bool
    let displayedLikes: Int
    let rating: Int
    let isSelected: Bool
    let onTap: () -> Void
    let onFavorite: () -> Void
    
    
    @ScaledMetric(
        relativeTo: .body
    )
    private var cardWidth: CGFloat = 170
    
    
    @ScaledMetric(
        relativeTo: .body
    )
    private var imageHeight: CGFloat = 205
    
    
    var body: some View {
        
        ZStack(
            alignment: .topTrailing
        ) {
            
            Button(
                action: onTap
            ) {
                
                cardContent
            }
            .buttonStyle(
                .plain
            )
            .accessibilityLabel(
                accessibilityDescription
            )
            .accessibilityHint(
                isSelected
                ? "Article actuellement sélectionné."
                : "Ouvre la fiche de cet article."
            )
            
            
            favoriteButton
                .padding(
                    .trailing,
                    8
                )
                .padding(
                    .top,
                    max(
                        imageHeight - 48,
                        8
                    )
                )
        }
        .frame(
            width: cardWidth,
            alignment: .leading
        )
        .padding(4)
        .background(
            
            RoundedRectangle(
                cornerRadius: 16
            )
            .fill(
                isSelected
                ? Color.orange.opacity(0.08)
                : Color.clear
            )
        )
        .overlay {
            
            RoundedRectangle(
                cornerRadius: 16
            )
            .stroke(
                isSelected
                ? Color.orange
                : Color.clear,
                lineWidth:
                    isSelected
                    ? 2
                    : 0
            )
        }
        .animation(
            .easeInOut(
                duration: 0.15
            ),
            value: isSelected
        )
    }
    
    
    // MARK: - Card
    
    private var cardContent: some View {
        
        VStack(
            alignment: .leading,
            spacing: 8
        ) {
            
            productImage
            
            
            HStack(
                alignment: .firstTextBaseline,
                spacing: 8
            ) {
                
                Text(
                    item.name
                )
                .font(
                    .headline
                )
                .foregroundStyle(
                    .primary
                )
                .multilineTextAlignment(
                    .leading
                )
                .lineLimit(2)
                
                
                Spacer(
                    minLength: 4
                )
                
                
                if rating > 0 {
                    
                    HStack(
                        spacing: 4
                    ) {
                        
                        Image(
                            systemName: "star.fill"
                        )
                        .foregroundStyle(
                            .orange
                        )
                        .accessibilityHidden(
                            true
                        )
                        
                        
                        Text(
                            "\(rating)"
                        )
                        .font(
                            .caption
                        )
                        .foregroundStyle(
                            .primary
                        )
                    }
                    .accessibilityElement(
                        children: .combine
                    )
                    .accessibilityIdentifier(
                        "cardRating_\(item.id)"
                    )
                    .accessibilityLabel(
                        "Votre note"
                    )
                    .accessibilityValue(
                        "\(rating) sur 5"
                    )
                }
            }
            
            
            priceSection
        }
    }
    
    
    // MARK: - Image
    
    private var productImage: some View {
        
        AsyncImage(
            url: item.picture.url
        ) { phase in
            
            switch phase {
                
            case .empty:
                
                ZStack {
                    
                    Color.secondary
                        .opacity(0.08)
                    
                    ProgressView()
                }
                
                
            case .success(let image):
                
                image
                    .resizable()
                    .scaledToFill()
                
                
            case .failure:
                
                ZStack {
                    
                    Color.secondary
                        .opacity(0.08)
                    
                    
                    Image(
                        systemName: "photo"
                    )
                    .font(
                        .title2
                    )
                    .foregroundStyle(
                        .secondary
                    )
                }
                
                
            @unknown default:
                
                EmptyView()
            }
        }
        .frame(
            width: cardWidth,
            height: imageHeight
        )
        .clipped()
        .clipShape(
            RoundedRectangle(
                cornerRadius: 14
            )
        )
        .accessibilityHidden(
            true
        )
    }
    
    
    // MARK: - Price
    
    private var priceSection: some View {
        
        HStack(
            alignment: .firstTextBaseline,
            spacing: 0
        ) {
            
            Text(
                item.price,
                format:
                    .currency(
                        code: "EUR"
                    )
            )
            .font(
                .subheadline
            )
            .fontWeight(
                .semibold
            )
            .foregroundStyle(
                .primary
            )
            
            
            if item.hasDiscount {
                
                Spacer(
                    minLength: 12
                )
                
                
                Text(
                    item.originalPrice,
                    format:
                        .currency(
                            code: "EUR"
                        )
                )
                .font(
                    .caption
                )
                .foregroundStyle(
                    .secondary
                )
                .strikethrough(
                    true,
                    color: .secondary
                )
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }
    
    
    // MARK: - Favorite
    
    private var favoriteButton: some View {
        
        Button(
            action: onFavorite
        ) {
            
            Label(
                "\(displayedLikes)",
                systemImage:
                    isFavorite
                    ? "heart.fill"
                    : "heart"
            )
            .font(
                .caption.bold()
            )
            .foregroundStyle(
                .primary
            )
            .padding(
                .horizontal,
                10
            )
            .padding(
                .vertical,
                8
            )
            .background(
                .regularMaterial
            )
            .clipShape(
                Capsule()
            )
            .frame(
                minWidth: 44,
                minHeight: 44
            )
        }
        .buttonStyle(
            .plain
        )
        .accessibilityLabel(
            isFavorite
            ? "Retirer \(item.name) des favoris"
            : "Ajouter \(item.name) aux favoris"
        )
        .accessibilityValue(
            "\(displayedLikes) favoris"
        )
    }
    
    
    // MARK: - Accessibility
    
    private var accessibilityDescription: String {
        
        var components = [
            item.name,
            item.picture.description,
            "Prix \(item.formattedPrice)"
        ]
        
        
        if item.hasDiscount {
            
            components.append(
                "Ancien prix \(item.formattedOriginalPrice)"
            )
        }
        
        
        components.append(
            "\(displayedLikes) favoris"
        )
        
        
        if rating > 0 {
            
            components.append(
                "Votre note \(rating) sur 5"
            )
        }
        
        
        if isSelected {
            
            components.append(
                "Article sélectionné"
            )
        }
        
        
        return components.joined(
            separator: ", "
        )
    }
}
