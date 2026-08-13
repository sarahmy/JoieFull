//
//  APITests.swift
//  JoiefullTests
//
//  Created by Sarah Maimoun on 14/08/2026.
//




import XCTest
import Foundation
@testable import Joiefull

private final class TestURLProtocol: URLProtocol {
    
    override class func canInit(
        with request: URLRequest
    ) -> Bool {
        
        true
    }
    
    
    override class func canonicalRequest(
        for request: URLRequest
    ) -> URLRequest {
        
        request
    }
    
    
    override func startLoading() {
        
        guard let url =
                request.url else {
            return
        }
        
        
        let data: Data
        let response: URLResponse
        
        
        switch url.path {
            
        case "/success":
            
            data =
                Data(
                    """
                    [
                        {
                            "id": 1,
                            "picture": {
                                "url": "https://example.com/image.jpg",
                                "description": "Un pull vert"
                            },
                            "name": "Pull vert",
                            "category": "TOPS",
                            "likes": 10,
                            "price": 29.99,
                            "original_price": 39.99
                        }
                    ]
                    """.utf8
                )
            
            
            response =
                HTTPURLResponse(
                    url: url,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: nil
                )!
            
            
        case "/server-error":
            
            data = Data()
            
            
            response =
                HTTPURLResponse(
                    url: url,
                    statusCode: 500,
                    httpVersion: nil,
                    headerFields: nil
                )!
            
            
        case "/invalid-json":
            
            data =
                Data(
                    "données incorrectes".utf8
                )
            
            
            response =
                HTTPURLResponse(
                    url: url,
                    statusCode: 200,
                    httpVersion: nil,
                    headerFields: nil
                )!
            
            
        default:
            
            data = Data()
            
            
            response =
                URLResponse(
                    url: url,
                    mimeType:
                        "application/json",
                    expectedContentLength:
                        0,
                    textEncodingName:
                        nil
                )
        }
        
        
        client?.urlProtocol(
            self,
            didReceive: response,
            cacheStoragePolicy: .notAllowed
        )
        
        
        client?.urlProtocol(
            self,
            didLoad: data
        )
        
        
        client?.urlProtocolDidFinishLoading(
            self
        )
    }
    
    
    override func stopLoading() {
        
    }
}


@MainActor
final class APITests: XCTestCase {
    
    // MARK: - Success
    
    func testAPILoadsClothes() async throws {
        
        let service =
            makeService(
                path: "success"
            )
        
        
        let items =
            try await service
                .fetchClothes()
        
        
        XCTAssertEqual(
            items.count,
            1
        )
        
        
        let item =
            try XCTUnwrap(
                items.first
            )
        
        
        let name =
            item.name
        
        let category =
            item.category
        
        
        XCTAssertEqual(
            name,
            "Pull vert"
        )
        
        XCTAssertEqual(
            category,
            .tops
        )
    }
    
    
    // MARK: - HTTP Error
    
    func testAPIHandlesServerError() async {
        
        let service =
            makeService(
                path:
                    "server-error"
            )
        
        
        do {
            
            _ =
                try await service
                    .fetchClothes()
            
            
            XCTFail(
                "Une erreur était attendue."
            )
            
        } catch let error
                    as ClothingAPIError {
            
            switch error {
                
            case .badStatusCode(
                let code
            ):
                
                XCTAssertEqual(
                    code,
                    500
                )
                
                
            default:
                
                XCTFail(
                    "Mauvaise erreur reçue."
                )
            }
            
        } catch {
            
            XCTFail(
                "Erreur inattendue."
            )
        }
    }
    
    
    // MARK: - JSON Error
    
    func testAPIHandlesInvalidJSON() async {
        
        let service =
            makeService(
                path:
                    "invalid-json"
            )
        
        
        do {
            
            _ =
                try await service
                    .fetchClothes()
            
            
            XCTFail(
                "Une erreur était attendue."
            )
            
        } catch let error
                    as ClothingAPIError {
            
            switch error {
                
            case .decodingError:
                break
                
            default:
                
                XCTFail(
                    "Une erreur de décodage était attendue."
                )
            }
            
        } catch {
            
            XCTFail(
                "Erreur inattendue."
            )
        }
    }
    
    
    // MARK: - Invalid Response
    
    func testAPIHandlesInvalidResponse() async {
        
        let service =
            makeService(
                path:
                    "invalid-response"
            )
        
        
        do {
            
            _ =
                try await service
                    .fetchClothes()
            
            
            XCTFail(
                "Une erreur était attendue."
            )
            
        } catch let error
                    as ClothingAPIError {
            
            switch error {
                
            case .invalidResponse:
                break
                
            default:
                
                XCTFail(
                    "Une réponse invalide était attendue."
                )
            }
            
        } catch {
            
            XCTFail(
                "Erreur inattendue."
            )
        }
    }
    
    
    // MARK: - Error Messages
    
    func testAPIErrorMessages() {
        
        XCTAssertEqual(
            ClothingAPIError
                .invalidResponse
                .errorDescription,
            "La réponse du serveur est invalide."
        )
        
        
        XCTAssertEqual(
            ClothingAPIError
                .badStatusCode(404)
                .errorDescription,
            "Le serveur a renvoyé l’erreur HTTP 404."
        )
        
        
        XCTAssertEqual(
            ClothingAPIError
                .decodingError
                .errorDescription,
            "Les données reçues n’ont pas pu être lues."
        )
    }
    
    
    // MARK: - Service
    
    private func makeService(
        path: String
    ) -> ClothingAPIService {
        
        let configuration =
            URLSessionConfiguration
                .ephemeral
        
        
        configuration.protocolClasses = [
            TestURLProtocol.self
        ]
        
        
        let session =
            URLSession(
                configuration:
                    configuration
            )
        
        
        return ClothingAPIService(
            endpoint:
                URL(
                    string:
                        "https://example.com/\(path)"
                )!,
            session:
                session
        )
    }
}
