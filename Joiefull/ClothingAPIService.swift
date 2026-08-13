//
//  ClothingAPIService.swift
//  Joiefull
//
//  Created by Sarah Maimoun on 14/08/2026.
//
import Foundation

protocol ClothingAPIServiceProtocol {
    func fetchClothes() async throws -> [ClothingItem]
}


enum ClothingAPIError: LocalizedError {
    
    case invalidResponse
    case badStatusCode(Int)
    case decodingError
    
    
    var errorDescription: String? {
        
        switch self {
            
        case .invalidResponse:
            return "La réponse du serveur est invalide."
            
        case .badStatusCode(let statusCode):
            return "Le serveur a renvoyé l’erreur HTTP \(statusCode)."
            
        case .decodingError:
            return "Les données reçues n’ont pas pu être lues."
        }
    }
}


struct ClothingAPIService: ClothingAPIServiceProtocol {
    
    private let endpoint: URL
    private let session: URLSession
    
    
    init(
        endpoint: URL = URL(
            string: "https://raw.githubusercontent.com/OpenClassrooms-Student-Center/Cr-ez-une-interface-dynamique-et-accessible-avec-SwiftUI/main/api/clothes.json"
        )!,
        session: URLSession = .shared
    ) {
        self.endpoint = endpoint
        self.session = session
    }
    
    
    func fetchClothes() async throws -> [ClothingItem] {
        
        let (data, response) = try await session.data(
            from: endpoint
        )
        
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ClothingAPIError.invalidResponse
        }
        
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw ClothingAPIError.badStatusCode(
                httpResponse.statusCode
            )
        }
        
        
        do {
            
            return try JSONDecoder().decode(
                [ClothingItem].self,
                from: data
            )
            
        } catch {
            
            throw ClothingAPIError.decodingError
        }
    }
}
