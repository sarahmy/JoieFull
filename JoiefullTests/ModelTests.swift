//
//  ModelTests.swift
//  JoiefullTests
//
//  Created by Sarah Maimoun on 14/08/2026.
//

import XCTest
@testable import Joiefull

@MainActor
final class ModelTests: XCTestCase {
    
    // MARK: - ClothingItem
    
    func testClothingItemDecoding() throws {
        
        let json = """
        {
            "id": 1,
            "picture": {
                "url": "https://example.com/image.jpg",
                "description": "Un pull vert"
            },
            "name": "Pull vert",
            "category": "TOPS",
            "likes": 12,
            "price": 29.99,
            "original_price": 39.99
        }
        """
        
        
        let data =
            try XCTUnwrap(
                json.data(
                    using: .utf8
                )
            )
        
        
        let item =
            try JSONDecoder().decode(
                ClothingItem.self,
                from: data
            )
        
        
        XCTAssertEqual(
            item.id,
            1
        )
        
        XCTAssertEqual(
            item.name,
            "Pull vert"
        )
        
        XCTAssertEqual(
            item.category,
            .tops
        )
        
        XCTAssertEqual(
            item.picture.description,
            "Un pull vert"
        )
        
        XCTAssertEqual(
            item.price,
            29.99
        )
        
        XCTAssertEqual(
            item.originalPrice,
            39.99
        )
    }
    
    
    func testDiscount() {
        
        let discountedItem =
            makeItem(
                price: 30,
                originalPrice: 40
            )
        
        
        let normalItem =
            makeItem(
                price: 40,
                originalPrice: 40
            )
        
        
        XCTAssertTrue(
            discountedItem.hasDiscount
        )
        
        XCTAssertFalse(
            normalItem.hasDiscount
        )
    }
    
    
    func testDetailDescription() {
        
        let item =
            makeItem()
        
        
        XCTAssertTrue(
            item.detailDescription
                .contains(
                    item.name
                )
        )
        
        
        XCTAssertTrue(
            item.detailDescription
                .contains(
                    "hauts"
                )
        )
    }
    
    
    // MARK: - Categories
    
    func testCategoryNames() {
        
        XCTAssertEqual(
            ClothingByCategory.tops.displayName,
            "Hauts"
        )
        
        XCTAssertEqual(
            ClothingByCategory.bottoms.displayName,
            "Bas"
        )
        
        XCTAssertEqual(
            ClothingByCategory.accessories.displayName,
            "Sacs"
        )
        
        XCTAssertEqual(
            ClothingByCategory.shoes.displayName,
            "Chaussures"
        )
    }
    
    
    // MARK: - UserInteraction
    
    func testEmptyInteractionHasNoReview() {
        
        let interaction =
            UserInteraction()
        
        
        XCTAssertFalse(
            interaction.hasSavedReview
        )
    }
    
    
    func testRatingCreatesReview() {
        
        let interaction =
            UserInteraction(
                rating: 4
            )
        
        
        XCTAssertTrue(
            interaction.hasSavedReview
        )
    }
    
    
    func testCommentCreatesReview() {
        
        let interaction =
            UserInteraction(
                comment: "Très joli"
            )
        
        
        XCTAssertTrue(
            interaction.hasSavedReview
        )
    }
    
    
    func testEmptySpacesDoNotCreateReview() {
        
        let interaction =
            UserInteraction(
                comment: "    \n   "
            )
        
        
        XCTAssertFalse(
            interaction.hasSavedReview
        )
    }
    
    
    // MARK: - Data
    
    private func makeItem(
        price: Double = 29.99,
        originalPrice: Double = 39.99
    ) -> ClothingItem {
        
        ClothingItem(
            id: 1,
            picture:
                ClothingPicture(
                    url:
                        URL(
                            string:
                                "https://example.com/image.jpg"
                        )!,
                    description:
                        "Un pull vert"
                ),
            name:
                "Pull vert",
            category:
                .tops,
            likes:
                10,
            price:
                price,
            originalPrice:
                originalPrice
        )
    }
}
