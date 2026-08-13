//
//  StoreTests.swift
//  JoiefullTests
//
//  Created by Sarah Maimoun on 14/08/2026.
//



import XCTest
@testable import Joiefull

@MainActor
final class StoreTests: XCTestCase {
    
    private var defaults:
        UserDefaults!
    
    private var suiteName:
        String!
    
    
    override func setUp() {
        
        super.setUp()
        
        
        suiteName =
            "StoreTests.\(UUID().uuidString)"
        
        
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
    
    
    // MARK: - Empty
    
    func testStoreStartsEmpty() {
        
        let store =
            UserInteractionStore(
                userDefaults:
                    defaults
            )
        
        
        XCTAssertFalse(
            store.isFavorite(1)
        )
        
        XCTAssertEqual(
            store.rating(for: 1),
            0
        )
        
        XCTAssertEqual(
            store.comment(for: 1),
            ""
        )
    }
    
    
    // MARK: - Favorite
    
    func testFavoriteCanBeChanged() {
        
        let store =
            UserInteractionStore(
                userDefaults:
                    defaults
            )
        
        
        store.toggleFavorite(
            for: 1
        )
        
        
        XCTAssertTrue(
            store.isFavorite(1)
        )
        
        
        store.toggleFavorite(
            for: 1
        )
        
        
        XCTAssertFalse(
            store.isFavorite(1)
        )
    }
    
    
    // MARK: - Review
    
    func testReviewCanBeSaved() {
        
        let store =
            UserInteractionStore(
                userDefaults:
                    defaults
            )
        
        
        store.saveReview(
            for: 1,
            rating: 4,
            comment:
                "  Très joli  "
        )
        
        
        XCTAssertEqual(
            store.rating(for: 1),
            4
        )
        
        
        XCTAssertEqual(
            store.comment(for: 1),
            "Très joli"
        )
    }
    
    
    func testRatingStaysBetweenZeroAndFive() {
        
        let store =
            UserInteractionStore(
                userDefaults:
                    defaults
            )
        
        
        store.saveReview(
            for: 1,
            rating: 10,
            comment: ""
        )
        
        
        XCTAssertEqual(
            store.rating(for: 1),
            5
        )
        
        
        store.saveReview(
            for: 1,
            rating: -5,
            comment: ""
        )
        
        
        XCTAssertEqual(
            store.rating(for: 1),
            0
        )
    }
    
    
    // MARK: - Persistence
    
    func testDataIsRestored() {
        
        let firstStore =
            UserInteractionStore(
                userDefaults:
                    defaults
            )
        
        
        firstStore.toggleFavorite(
            for: 1
        )
        
        
        firstStore.saveReview(
            for: 1,
            rating: 5,
            comment:
                "Excellent"
        )
        
        
        let secondStore =
            UserInteractionStore(
                userDefaults:
                    defaults
            )
        
        
        XCTAssertTrue(
            secondStore.isFavorite(1)
        )
        
        
        XCTAssertEqual(
            secondStore.rating(for: 1),
            5
        )
        
        
        XCTAssertEqual(
            secondStore.comment(for: 1),
            "Excellent"
        )
    }
}
