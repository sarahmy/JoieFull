//
//  ViewModelTests.swift
//  JoiefullTests
//
//  Created by Sarah Maimoun on 14/08/2026.
//



import XCTest
@testable import Joiefull

private enum TestError: Error {
    case failed
}


private struct TestAPI:
    ClothingAPIServiceProtocol {
    
    let result:
        Result<
            [ClothingItem],
            Error
        >
    
    
    func fetchClothes()
        async throws
        -> [ClothingItem] {
        
        try result.get()
    }
}


@MainActor
final class ViewModelTests: XCTestCase {
    
    private var defaults:
        UserDefaults!
    
    private var suiteName:
        String!
    
    
    override func setUp() {
        
        super.setUp()
        
        
        suiteName =
            "ViewModelTests.\(UUID().uuidString)"
        
        
        defaults =
            UserDefaults(
                suiteName:
                    suiteName
            )!
        
        
        defaults
            .removePersistentDomain(
                forName:
                    suiteName
            )
    }
    
    
    override func tearDown() {
        
        defaults
            .removePersistentDomain(
                forName:
                    suiteName
            )
        
        
        defaults = nil
        suiteName = nil
        
        
        super.tearDown()
    }
    
    
    // MARK: - CatalogViewModel
    
    func testCatalogLoadsItems()
        async {
        
        let viewModel =
            CatalogViewModel(
                apiService:
                    TestAPI(
                        result:
                            .success(
                                makeItems()
                            )
                    )
            )
        
        
        await viewModel
            .loadClothes()
        
        
        XCTAssertEqual(
            viewModel.items.count,
            4
        )
        
        
        XCTAssertFalse(
            viewModel.isLoading
        )
        
        
        XCTAssertNil(
            viewModel.errorMessage
        )
    }
    
    
    func testCatalogHandlesError()
        async {
        
        let viewModel =
            CatalogViewModel(
                apiService:
                    TestAPI(
                        result:
                            .failure(
                                TestError.failed
                            )
                    )
            )
        
        
        await viewModel
            .loadClothes()
        
        
        XCTAssertTrue(
            viewModel.items.isEmpty
        )
        
        
        XCTAssertNotNil(
            viewModel.errorMessage
        )
    }
    
    
    func testCatalogSearch()
        async {
        
        let viewModel =
            await makeCatalog()
        
        
        viewModel.searchText =
            "Pull"
        
        
        XCTAssertEqual(
            viewModel.filteredItems.count,
            1
        )
        
        
        XCTAssertEqual(
            viewModel.filteredItems.first?.name,
            "Pull vert"
        )
    }
    
    
    func testCatalogSearchByCategory()
        async {
        
        let viewModel =
            await makeCatalog()
        
        
        viewModel.searchText =
            "Sacs"
        
        
        XCTAssertEqual(
            viewModel.filteredItems.count,
            1
        )
        
        
        XCTAssertEqual(
            viewModel.filteredItems.first?.category,
            .accessories
        )
    }
    
    
    func testCatalogNoResult()
        async {
        
        let viewModel =
            await makeCatalog()
        
        
        viewModel.searchText =
            "Article introuvable"
        
        
        XCTAssertTrue(
            viewModel.filteredItems.isEmpty
        )
        
        
        XCTAssertTrue(
            viewModel.hasNoSearchResult
        )
    }
    
    
    func testEmptySearchShowsEverything()
        async {
        
        let viewModel =
            await makeCatalog()
        
        
        viewModel.searchText =
            "   "
        
        
        XCTAssertEqual(
            viewModel.filteredItems.count,
            4
        )
        
        
        XCTAssertFalse(
            viewModel.hasNoSearchResult
        )
    }
    
    
    func testCatalogCategories()
        async {
        
        let viewModel =
            await makeCatalog()
        
        
        XCTAssertEqual(
            viewModel.availableCategories.count,
            4
        )
        
        
        XCTAssertEqual(
            viewModel.items(
                for: .tops
            ).count,
            1
        )
    }
    
    
    // MARK: - ClothingDetailViewModel
    
    func testDetailStartsEmpty() {
        
        let viewModel =
            makeDetail()
        
        
        XCTAssertEqual(
            viewModel.rating,
            0
        )
        
        
        XCTAssertEqual(
            viewModel.comment,
            ""
        )
        
        
        XCTAssertFalse(
            viewModel.isFavorite
        )
        
        
        XCTAssertTrue(
            viewModel.isEditingReview
        )
        
        
        XCTAssertFalse(
            viewModel.canSaveReview
        )
    }
    
    
    func testFavoriteCanBeChanged() {
        
        let viewModel =
            makeDetail()
        
        
        let initialLikes =
            viewModel.displayedLikes
        
        
        viewModel.toggleFavorite()
        
        
        XCTAssertTrue(
            viewModel.isFavorite
        )
        
        
        XCTAssertEqual(
            viewModel.displayedLikes,
            initialLikes + 1
        )
        
        
        viewModel.toggleFavorite()
        
        
        XCTAssertFalse(
            viewModel.isFavorite
        )
    }
    
    
    func testRatingIsLimited() {
        
        let viewModel =
            makeDetail()
        
        
        viewModel.setRating(10)
        
        
        XCTAssertEqual(
            viewModel.rating,
            5
        )
        
        
        viewModel.setRating(-5)
        
        
        XCTAssertEqual(
            viewModel.rating,
            0
        )
        
        
        viewModel.increaseRating()
        
        
        XCTAssertEqual(
            viewModel.rating,
            1
        )
        
        
        viewModel.decreaseRating()
        
        
        XCTAssertEqual(
            viewModel.rating,
            0
        )
    }
    
    
    func testReviewCanBeSaved() {
        
        let viewModel =
            makeDetail()
        
        
        viewModel.rating = 4
        
        viewModel.comment =
            "Très beau"
        
        
        XCTAssertTrue(
            viewModel.canSaveReview
        )
        
        
        viewModel.saveReview()
        
        
        XCTAssertTrue(
            viewModel.hasSavedReview
        )
        
        
        XCTAssertFalse(
            viewModel.isEditingReview
        )
        
        
        XCTAssertEqual(
            viewModel.comment,
            "Très beau"
        )
        
        
        XCTAssertEqual(
            viewModel.confirmationMessage,
            "Votre avis a été enregistré."
        )
    }
    
    
    func testEmptyReviewIsNotSaved() {
        
        let viewModel =
            makeDetail()
        
        
        viewModel.saveReview()
        
        
        XCTAssertFalse(
            viewModel.hasSavedReview
        )
        
        
        XCTAssertTrue(
            viewModel.isEditingReview
        )
    }
    
    
    func testSavedReviewCanBeEditedAndCancelled() {
        
        let store =
            UserInteractionStore(
                userDefaults:
                    defaults
            )
        
        
        store.saveReview(
            for: 1,
            rating: 5,
            comment:
                "Excellent"
        )
        
        
        let viewModel =
            ClothingDetailViewModel(
                item:
                    makeItems()[0],
                interactionStore:
                    store
            )
        
        
        XCTAssertFalse(
            viewModel.isEditingReview
        )
        
        
        viewModel.startEditingReview()
        
        
        XCTAssertTrue(
            viewModel.isEditingReview
        )
        
        
        viewModel.rating = 1
        
        viewModel.comment =
            "Modification"
        
        
        viewModel.cancelEditingReview()
        
        
        XCTAssertEqual(
            viewModel.rating,
            5
        )
        
        
        XCTAssertEqual(
            viewModel.comment,
            "Excellent"
        )
        
        
        XCTAssertFalse(
            viewModel.isEditingReview
        )
    }
    
    
    func testShareTextContainsReview() {
        
        let viewModel =
            makeDetail()
        
        
        viewModel.rating = 5
        
        viewModel.comment =
            "Super produit"
        
        
        let text =
            viewModel.shareText
        
        
        XCTAssertTrue(
            text.contains(
                viewModel.item.name
            )
        )
        
        
        XCTAssertTrue(
            text.contains(
                "5 sur 5"
            )
        )
        
        
        XCTAssertTrue(
            text.contains(
                "Super produit"
            )
        )
    }
    
    
    // MARK: - MainViewModel
    
    func testPhoneSelection() {
        
        let viewModel =
            MainViewModel()
        
        
        let item =
            makeItems()[0]
        
        
        viewModel.select(
            item
        )
        
        
        XCTAssertEqual(
            viewModel.selectedItem?.id,
            item.id
        )
        
        
        XCTAssertTrue(
            viewModel.isShowingDetail
        )
        
        
        viewModel.closeDetail()
        
        
        XCTAssertNil(
            viewModel.selectedItem
        )
        
        
        XCTAssertFalse(
            viewModel.isShowingDetail
        )
    }
    
    
    func testTabletSelection() {
        
        let viewModel =
            MainViewModel()
        
        
        let first =
            makeItems()[0]
        
        let second =
            makeItems()[1]
        
        
        viewModel.selectForTablet(
            first
        )
        
        
        XCTAssertEqual(
            viewModel.selectedItem?.id,
            first.id
        )
        
        
        viewModel.selectForTablet(
            second
        )
        
        
        XCTAssertEqual(
            viewModel.selectedItem?.id,
            second.id
        )
        
        
        viewModel.selectForTablet(
            second
        )
        
        
        XCTAssertNil(
            viewModel.selectedItem
        )
    }
    
    
    func testClearTabletSelection() {
        
        let viewModel =
            MainViewModel()
        
        
        viewModel.selectForTablet(
            makeItems()[0]
        )
        
        
        viewModel.clearSelection()
        
        
        XCTAssertNil(
            viewModel.selectedItem
        )
    }
    
    
    // MARK: - Data
    
    private func makeCatalog()
        async -> CatalogViewModel {
        
        let viewModel =
            CatalogViewModel(
                apiService:
                    TestAPI(
                        result:
                            .success(
                                makeItems()
                            )
                    )
            )
        
        
        await viewModel
            .loadClothes()
        
        
        return viewModel
    }
    
    
    private func makeDetail()
        -> ClothingDetailViewModel {
        
        let store =
            UserInteractionStore(
                userDefaults:
                    defaults
            )
        
        
        return ClothingDetailViewModel(
            item:
                makeItems()[0],
            interactionStore:
                store
        )
    }
    
    
    private func makeItems()
        -> [ClothingItem] {
        
        [
            
            makeItem(
                id: 1,
                name: "Pull vert",
                category: .tops
            ),
            
            makeItem(
                id: 2,
                name: "Jean bleu",
                category: .bottoms
            ),
            
            makeItem(
                id: 3,
                name: "Sac orange",
                category: .accessories
            ),
            
            makeItem(
                id: 4,
                name: "Chaussures noires",
                category: .shoes
            )
        ]
    }
    
    
    private func makeItem(
        id: Int,
        name: String,
        category: ClothingByCategory
    ) -> ClothingItem {
        
        ClothingItem(
            id: id,
            picture:
                ClothingPicture(
                    url:
                        URL(
                            string:
                                "https://example.com/\(id).jpg"
                        )!,
                    description:
                        name
                ),
            name:
                name,
            category:
                category,
            likes:
                10,
            price:
                29.99,
            originalPrice:
                39.99
        )
    }
}
