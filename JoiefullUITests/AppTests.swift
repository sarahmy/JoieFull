//
//  AppTests.swift
//  JoiefullUITests
//
//  Created by Sarah Maimoun on 13/08/2026.
//



import XCTest

final class AppTests: XCTestCase {
    
    private var app: XCUIApplication!
    
    
    override func setUpWithError() throws {
        
        continueAfterFailure = false
        
        app = XCUIApplication()
        app.launch()
    }
    
    
    // MARK: - Catalog
    
    func testCatalogOpens() {
        
        let navigationBar =
            app.navigationBars["Joiefull"]
        
        XCTAssertTrue(
            navigationBar.waitForExistence(
                timeout: 10
            )
        )
    }
    
    
    // MARK: - Article
    
    func testArticleOpens() {
        
        let firstArticle =
            app.buttons.firstMatch
        
        XCTAssertTrue(
            firstArticle.waitForExistence(
                timeout: 10
            )
        )
        
        firstArticle.tap()
        
        
        let reviewTitle =
            app.staticTexts["reviewTitle"]
        
        XCTAssertTrue(
            reviewTitle.waitForExistence(
                timeout: 5
            )
        )
    }
    
    
    // MARK: - Search
    
    func testSearch() {
        
        let searchField =
            app.searchFields.firstMatch
        
        XCTAssertTrue(
            searchField.waitForExistence(
                timeout: 10
            )
        )
        
        
        searchField.tap()
        
        searchField.typeText(
            "haut"
        )
        
        
        XCTAssertTrue(
            searchField.exists
        )
    }
    
    
    // MARK: - Favorite And Review
    
    func testFavoriteAndReview() {
        
        let firstArticle =
            app.buttons.firstMatch
        
        XCTAssertTrue(
            firstArticle.waitForExistence(
                timeout: 10
            )
        )
        
        firstArticle.tap()
        
        
        let reviewTitle =
            app.staticTexts["reviewTitle"]
        
        XCTAssertTrue(
            reviewTitle.waitForExistence(
                timeout: 5
            )
        )
        
        
        // Favori
        
        let favoriteButton =
            app.buttons["detailFavoriteButton"]
        
        XCTAssertTrue(
            favoriteButton.waitForExistence(
                timeout: 5
            )
        )
        
        favoriteButton.tap()
        
        
        // Scroll vers l'avis
        
        let detailScrollView =
            app.scrollViews["detailScrollView"]
        
        XCTAssertTrue(
            detailScrollView.exists
        )
        
        detailScrollView.swipeUp()
        
        
        // Note
        
        let ratingControl =
            app.otherElements["ratingControl"]
        
        XCTAssertTrue(
            ratingControl.waitForExistence(
                timeout: 5
            )
        )
        
        
        ratingControl.adjust(
            toNormalizedSliderPosition: 0.8
        )
        
        
        // Commentaire
        
        let commentEditor =
            app.textViews["reviewCommentEditor"]
        
        XCTAssertTrue(
            commentEditor.waitForExistence(
                timeout: 5
            )
        )
        
        commentEditor.tap()
        
        commentEditor.typeText(
            "Très bon article"
        )
        
        
        // Enregistrement
        
        let saveButton =
            app.buttons["saveReviewButton"]
        
        XCTAssertTrue(
            saveButton.exists
        )
        
        saveButton.tap()
        
        
        // L'avis est maintenant enregistré
        
        let editButton =
            app.buttons["editReviewButton"]
        
        XCTAssertTrue(
            editButton.waitForExistence(
                timeout: 5
            )
        )
        
        
        // La note doit également apparaître
        // dans la partie produit.
        
        detailScrollView.swipeDown()
        
        
        let detailRating =
            app.otherElements["detailRating"]
        
        XCTAssertTrue(
            detailRating.waitForExistence(
                timeout: 5
            )
        )
    }
}
