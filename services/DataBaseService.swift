//
//  DataBaseService.swift
//  GymApp
//
//  Created by Fabrice Kouonang on 2025-08-21.
//

import Foundation
import Observation
import FirebaseDatabase

@Observable
class DataBaseService {
    static let shared = DataBaseService()
    
    // MARK: - Firebase reference
    private let refChallenges = Database.database().reference().child("challenges")
    
    // MARK: - Local Data
    var challenges: [Challenge] = []

    // MARK: - Init
    init() {
        getChallenges()
    }
    
    // MARK: - Challenge Methods

    /// Ajoute un nouveau défi
    func addChallenge(_ challenge: Challenge) {
        print("Adding challenge: \(challenge)")
        let key = refChallenges.childByAutoId().key ?? UUID().uuidString
        challenge.id = key
        refChallenges.child(key).setValue(challenge.toDictionary())
    }
    
    /// Récupère tous les défis depuis Firebase
    func getChallenges() {
        refChallenges.observe(.value) { snapshot in
            var list: [Challenge] = []
            for child in snapshot.children {
                if let childSnapshot = child as? DataSnapshot,
                   let challenge = Challenge(snapshot: childSnapshot) {
                    list.append(challenge)
                }
            }
            self.challenges = list.sorted { $0.timestamp > $1.timestamp }
        }
    }
    
    func updateChallenge(_ challenge: Challenge) {
        let ref = refChallenges.child(challenge.id)
        ref.updateChildValues(challenge.toDictionary())
        
        // Mettre à jour la liste locale
        if let index = challenges.firstIndex(where: { $0.id == challenge.id }) {
            challenges[index] = challenge
        }
    }

    /// Met à jour le score du challenger
    func updateChallengerScore(challengeId: String, challengerId: String, newScore: Int) {
        guard let challenge = challenges.first(where: { $0.id == challengeId }) else { return }
        challenge.updateChallengerScore(for: challengerId, newScore: newScore)
    }
    
    /// Ouvre ou ferme un défi
    func setChallengeOpen(challengeId: String, isOpen: Bool) {
        guard let challenge = challenges.first(where: { $0.id == challengeId }) else { return }
        challenge.updateIsOpen(to: isOpen)
    }
    
    /// Assigne un challenger au défi
    func assignChallenger(challengeId: String, userId: String, userName: String) {
        guard let challenge = challenges.first(where: { $0.id == challengeId }) else { return }
        challenge.setChallenger(userId: userId, userName: userName)
    }
}
