//
//  ClothingDetailView.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//



import SwiftUI

struct ClothingDetailView: View {
    
    @StateObject
    private var viewModel: ClothingDetailViewModel
    
    @AccessibilityFocusState
    private var confirmationIsFocused: Bool
    
    private let onClose: (() -> Void)?
    
    
    init(
        item: ClothingItem,
        interactionStore: UserInteractionStore,
        onClose: (() -> Void)? = nil
    ) {
        
        self.onClose = onClose
        
        _viewModel = StateObject(
            wrappedValue: ClothingDetailViewModel(
                item: item,
                interactionStore: interactionStore
            )
        )
    }
    
    
    var body: some View {
        
        ScrollView {
            
            VStack(
                alignment: .leading,
                spacing: 22
            ) {
                
                productImageSection
                
                productInformation
                
                Divider()
                
                reviewSection
                
                confirmationSection
            }
            .padding()
            .frame(
                maxWidth: 760,
                alignment: .leading
            )
            .frame(
                maxWidth: .infinity
            )
        }
        .accessibilityIdentifier(
            "detailScrollView"
        )
        .navigationTitle(
            viewModel.item.name
        )
        .navigationBarTitleDisplayMode(
            .inline
        )
        .toolbar {
            
            // MARK: Close
            
            if let onClose {
                
                ToolbarItem(
                    placement: .topBarLeading
                ) {
                    
                    Button {
                        
                        onClose()
                        
                    } label: {
                        
                        Image(
                            systemName: "xmark"
                        )
                    }
                    .frame(
                        minWidth: 44,
                        minHeight: 44
                    )
                    .accessibilityIdentifier(
                        "closeDetailButton"
                    )
                    .accessibilityLabel(
                        "Fermer la fiche de l'article"
                    )
                    .accessibilityHint(
                        "Retourne au catalogue complet."
                    )
                }
            }
            
            
            // MARK: Share
            
            ToolbarItem(
                placement: .topBarTrailing
            ) {
                
                ShareLink(
                    item: viewModel.shareText
                ) {
                    
                    Image(
                        systemName:
                            "square.and.arrow.up"
                    )
                }
                .frame(
                    minWidth: 44,
                    minHeight: 44
                )
                .accessibilityIdentifier(
                    "shareArticleButton"
                )
                .accessibilityLabel(
                    "Partager \(viewModel.item.name)"
                )
                .accessibilityHint(
                    "Ouvre les options de partage."
                )
            }
        }
        .onChange(
            of: viewModel.confirmationMessage
        ) { _, newValue in
            
            confirmationIsFocused =
                newValue != nil
        }
    }
    
    
    // MARK: - Image
    
    private var productImageSection: some View {
        
        ZStack(
            alignment: .bottomTrailing
        ) {
            
            AsyncImage(
                url:
                    viewModel
                    .item
                    .picture
                    .url
            ) { phase in
                
                switch phase {
                    
                case .empty:
                    
                    ZStack {
                        
                        Color.secondary
                            .opacity(0.08)
                        
                        ProgressView()
                    }
                    .frame(
                        maxWidth: .infinity,
                        minHeight: 320
                    )
                    
                    
                case .success(let image):
                    
                    image
                        .resizable()
                        .scaledToFit()
                    
                    
                case .failure:
                    
                    VStack(
                        spacing: 12
                    ) {
                        
                        Image(
                            systemName: "photo"
                        )
                        .font(
                            .largeTitle
                        )
                        
                        
                        Text(
                            "Image indisponible"
                        )
                    }
                    .foregroundStyle(
                        .secondary
                    )
                    .frame(
                        maxWidth: .infinity,
                        minHeight: 320
                    )
                    
                    
                @unknown default:
                    
                    EmptyView()
                }
            }
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 18
                )
            )
            .accessibilityLabel(
                viewModel
                    .item
                    .picture
                    .description
            )
            
            
            favoriteButton
                .padding(12)
        }
    }
    
    
    // MARK: - Favorite
    
    private var favoriteButton: some View {
        
        Button {
            
            viewModel.toggleFavorite()
            
        } label: {
            
            Label(
                "\(viewModel.displayedLikes)",
                systemImage:
                    viewModel.isFavorite
                    ? "heart.fill"
                    : "heart"
            )
            .padding(
                .horizontal,
                12
            )
            .padding(
                .vertical,
                9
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
        .accessibilityIdentifier(
            "detailFavoriteButton"
        )
        .accessibilityLabel(
            viewModel.isFavorite
            ? "Retirer \(viewModel.item.name) des favoris"
            : "Ajouter \(viewModel.item.name) aux favoris"
        )
        .accessibilityValue(
            "\(viewModel.displayedLikes) favoris"
        )
    }
    
    
    // MARK: - Product Information
    
    private var productInformation: some View {
        
        VStack(
            alignment: .leading,
            spacing: 14
        ) {
            
            HStack(
                alignment: .firstTextBaseline
            ) {
                
                Text(
                    viewModel.item.name
                )
                .font(
                    .title2.bold()
                )
                .accessibilityAddTraits(
                    .isHeader
                )
                
                
                Spacer()
                
                
                if viewModel.rating > 0 {
                    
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
                            "\(viewModel.rating)"
                        )
                        .font(
                            .headline
                        )
                    }
                    .accessibilityElement(
                        children: .combine
                    )
                    .accessibilityIdentifier(
                        "detailRating"
                    )
                    .accessibilityLabel(
                        "Votre note"
                    )
                    .accessibilityValue(
                        "\(viewModel.rating) sur 5"
                    )
                }
            }
            
            
            priceSection
            
            
            Text(
                viewModel
                    .item
                    .detailDescription
            )
            .font(
                .body
            )
            .foregroundStyle(
                .secondary
            )
        }
    }
    
    
    // MARK: - Price
    
    private var priceSection: some View {
        
        HStack(
            alignment: .firstTextBaseline,
            spacing: 0
        ) {
            
            Text(
                viewModel.item.price,
                format:
                    .currency(
                        code: "EUR"
                    )
            )
            .font(
                .headline
            )
            
            
            if viewModel
                .item
                .hasDiscount {
                
                Spacer(
                    minLength: 12
                )
                
                
                Text(
                    viewModel
                        .item
                        .originalPrice,
                    format:
                        .currency(
                            code: "EUR"
                        )
                )
                .foregroundStyle(
                    .secondary
                )
                .strikethrough(
                    true,
                    color: .secondary
                )
                .accessibilityLabel(
                    """
                    Ancien prix \
                    \(viewModel.item.formattedOriginalPrice)
                    """
                )
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }
    
    
    // MARK: - Review
    
    private var reviewSection: some View {
        
        VStack(
            alignment: .leading,
            spacing: 18
        ) {
            
            Text(
                "Votre avis"
            )
            .font(
                .headline
            )
            .accessibilityIdentifier(
                "reviewTitle"
            )
            .accessibilityAddTraits(
                .isHeader
            )
            
            
            if viewModel.isEditingReview {
                
                reviewEditor
                
            } else {
                
                savedReview
            }
        }
    }
    
    
    // MARK: - Review Editor
    
    private var reviewEditor: some View {
        
        VStack(
            alignment: .leading,
            spacing: 18
        ) {
            
            ratingEditor
            
            commentEditor
            
            
            Button {
                
                viewModel.saveReview()
                
            } label: {
                
                Label(
                    viewModel.hasSavedReview
                    ? "Enregistrer les modifications"
                    : "Enregistrer mon avis",
                    systemImage: "checkmark"
                )
                .frame(
                    maxWidth: .infinity
                )
            }
            .buttonStyle(
                .borderedProminent
            )
            .controlSize(
                .large
            )
            .disabled(
                !viewModel.canSaveReview
            )
            .accessibilityIdentifier(
                "saveReviewButton"
            )
            .accessibilityHint(
                "Enregistre votre note et votre commentaire."
            )
            
            
            if viewModel.hasSavedReview {
                
                Button {
                    
                    viewModel.cancelEditingReview()
                    
                } label: {
                    
                    Text(
                        "Annuler les modifications"
                    )
                    .frame(
                        maxWidth: .infinity
                    )
                }
                .accessibilityIdentifier(
                    "cancelReviewButton"
                )
                .accessibilityHint(
                    "Annule les modifications et réaffiche votre avis enregistré."
                )
            }
        }
    }
    
    
    // MARK: - Rating
    
    private var ratingEditor: some View {
        
        VStack(
            alignment: .leading,
            spacing: 8
        ) {
            
            Text(
                "Votre note"
            )
            .font(
                .subheadline.bold()
            )
            
            
            HStack(
                spacing: 4
            ) {
                
                ForEach(
                    1...5,
                    id: \.self
                ) { value in
                    
                    starButton(
                        for: value
                    )
                }
            }
            .accessibilityElement(
                children: .ignore
            )
            .accessibilityIdentifier(
                "ratingControl"
            )
            .accessibilityLabel(
                "Votre note"
            )
            .accessibilityValue(
                ratingAccessibilityValue
            )
            .accessibilityHint(
                "Balayez vers le haut ou vers le bas pour modifier la note."
            )
            .accessibilityAdjustableAction {
                direction in
                
                switch direction {
                    
                case .increment:
                    
                    viewModel
                        .increaseRating()
                    
                case .decrement:
                    
                    viewModel
                        .decreaseRating()
                    
                @unknown default:
                    
                    break
                }
            }
        }
    }
    
    
    // MARK: - Star Button
    
    private func starButton(
        for value: Int
    ) -> some View {
        
        let isSelected =
            value <= viewModel.rating
        
        
        return Button {
            
            viewModel.setRating(
                value
            )
            
        } label: {
            
            Image(
                systemName:
                    isSelected
                    ? "star.fill"
                    : "star"
            )
            .font(
                .title2
            )
            .foregroundStyle(
                isSelected
                ? Color.orange
                : Color.secondary
            )
            .frame(
                minWidth: 44,
                minHeight: 44
            )
        }
        .buttonStyle(
            .plain
        )
        .accessibilityHidden(
            true
        )
    }
    
    
    // MARK: - Rating Accessibility
    
    private var ratingAccessibilityValue: String {
        
        if viewModel.rating == 0 {
            
            return "Aucune note"
        }
        
        
        return "\(viewModel.rating) sur 5"
    }
    
    
    // MARK: - Comment
    
    private var commentEditor: some View {
        
        VStack(
            alignment: .leading,
            spacing: 8
        ) {
            
            Text(
                "Votre commentaire"
            )
            .font(
                .subheadline.bold()
            )
            
            
            ZStack(
                alignment: .topLeading
            ) {
                
                if viewModel.comment.isEmpty {
                    
                    Text(
                        "Partagez ici vos impressions sur cette pièce."
                    )
                    .foregroundStyle(
                        .secondary
                    )
                    .padding(
                        .horizontal,
                        12
                    )
                    .padding(
                        .vertical,
                        16
                    )
                    .allowsHitTesting(
                        false
                    )
                    .accessibilityHidden(
                        true
                    )
                }
                
                
                TextEditor(
                    text: $viewModel.comment
                )
                .frame(
                    minHeight: 120
                )
                .padding(4)
                .scrollContentBackground(
                    .hidden
                )
                .accessibilityIdentifier(
                    "reviewCommentEditor"
                )
                .accessibilityLabel(
                    "Votre commentaire"
                )
                .accessibilityHint(
                    "Écrivez votre avis sur cet article."
                )
            }
            .background(
                Color.secondary
                    .opacity(0.06)
            )
            .clipShape(
                RoundedRectangle(
                    cornerRadius: 12
                )
            )
            .overlay {
                
                RoundedRectangle(
                    cornerRadius: 12
                )
                .stroke(
                    Color.secondary
                        .opacity(0.3)
                )
            }
        }
    }
    
    
    // MARK: - Saved Review
    
    private var savedReview: some View {
        
        VStack(
            alignment: .leading,
            spacing: 14
        ) {
            
            savedRating
            
            
            if !viewModel
                .cleanedComment
                .isEmpty {
                
                Text(
                    viewModel.cleanedComment
                )
                .font(
                    .body
                )
                
            } else {
                
                Text(
                    "Vous n'avez pas ajouté de commentaire."
                )
                .font(
                    .body
                )
                .foregroundStyle(
                    .secondary
                )
            }
            
            
            Button {
                
                viewModel.startEditingReview()
                
            } label: {
                
                Label(
                    "Modifier mon avis",
                    systemImage: "pencil"
                )
            }
            .frame(
                minHeight: 44
            )
            .accessibilityIdentifier(
                "editReviewButton"
            )
            .accessibilityHint(
                "Permet de modifier votre note et votre commentaire."
            )
        }
    }
    
    
    // MARK: - Saved Rating
    
    private var savedRating: some View {
        
        HStack(
            spacing: 4
        ) {
            
            ForEach(
                1...5,
                id: \.self
            ) { value in
                
                savedStar(
                    for: value
                )
            }
        }
        .accessibilityElement(
            children: .ignore
        )
        .accessibilityLabel(
            "Votre note"
        )
        .accessibilityValue(
            ratingAccessibilityValue
        )
    }
    
    
    // MARK: - Saved Star
    
    private func savedStar(
        for value: Int
    ) -> some View {
        
        let isSelected =
            value <= viewModel.rating
        
        
        return Image(
            systemName:
                isSelected
                ? "star.fill"
                : "star"
        )
        .foregroundStyle(
            isSelected
            ? Color.orange
            : Color.secondary
        )
    }
    
    
    // MARK: - Confirmation
    
    @ViewBuilder
    private var confirmationSection: some View {
        
        if let message =
            viewModel.confirmationMessage {
            
            Label(
                message,
                systemImage:
                    "checkmark.circle.fill"
            )
            .font(
                .subheadline
            )
            .foregroundStyle(
                .secondary
            )
            .accessibilityIdentifier(
                "reviewConfirmation"
            )
            .accessibilityElement(
                children: .combine
            )
            .accessibilityFocused(
                $confirmationIsFocused
            )
        }
    }
}
