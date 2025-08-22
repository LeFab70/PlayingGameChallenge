//
//  Challenge.swift
//  GymApp
//
//  Created by Fabrice Kouonang on 2025-08-21.
//

import Foundation
import FirebaseDatabase

class Challenge: Identifiable {
    // MARK: - Properties
    var id: String                  // Identifiant unique du défi
    let userIdOwner: String         // ID du créateur du défi
    let userNameOwner: String       // Nom du créateur
    var userIdChallenger: String?   // ID du challenger (nil si non assigné)
    var userNameChallenger: String? // Nom du challenger
    var scoreOwner: Int             // Score du propriétaire
    var scoreChallenger: Int        // Score du challenger
    var timestamp: TimeInterval     // Date/heure de création
    var isOpen: Bool                // Indique si le défi est ouvert ou non

    // MARK: - Initializer
    init(
        id: String,
        userIdOwner: String,
        userNameOwner: String,
        userIdChallenger: String? = nil,
        userNameChallenger: String? = nil,
        scoreOwner: Int = 0,
        scoreChallenger: Int = 0,
        timestamp: TimeInterval = Date().timeIntervalSince1970,
        isOpen: Bool = false
    ) {
        self.id = id
        self.userIdOwner = userIdOwner
        self.userNameOwner = userNameOwner
        self.userIdChallenger = userIdChallenger
        self.userNameChallenger = userNameChallenger
        self.scoreOwner = scoreOwner
        self.scoreChallenger = scoreChallenger
        self.timestamp = timestamp
        self.isOpen = isOpen
    }

    // MARK: - Firebase snapshot initializer
    init?(snapshot: DataSnapshot) {
        guard let dict = snapshot.value as? [String: Any],
              let userIdOwner = dict["userIdOwner"] as? String,
              let userNameOwner = dict["userNameOwner"] as? String,
              let scoreOwner = dict["scoreOwner"] as? Int,
              let scoreChallenger = dict["scoreChallenger"] as? Int,
              let timestamp = dict["timestamp"] as? TimeInterval,
              let isOpen = dict["isOpen"] as? Bool else {
            return nil
        }

        self.id = dict["id"] as? String ?? snapshot.key
        self.userIdOwner = userIdOwner
        self.userNameOwner = userNameOwner
        self.userIdChallenger = dict["userIdChallenger"] as? String
        self.userNameChallenger = dict["userNameChallenger"] as? String
        self.scoreOwner = scoreOwner
        self.scoreChallenger = scoreChallenger
        self.timestamp = timestamp
        self.isOpen = isOpen
    }

    // MARK: - Convert to dictionary
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "userIdOwner": userIdOwner,
            "userNameOwner": userNameOwner,
            "userIdChallenger": userIdChallenger ?? "",
            "userNameChallenger": userNameChallenger ?? "",
            "scoreOwner": scoreOwner,
            "scoreChallenger": scoreChallenger,
            "timestamp": timestamp,
            "isOpen": isOpen
        ]
    }

    // MARK: - Firebase Updates

    /// Met à jour l'état "isOpen" du défi
    func updateIsOpen(to open: Bool, completion: ((Error?) -> Void)? = nil) {
        let ref = Database.database().reference().child("challenges").child(id)
        ref.updateChildValues(["isOpen": open]) { error, _ in
            completion?(error)
            if error == nil { self.isOpen = open }
        }
    }

    /// Met à jour le score du challenger
    func updateChallengerScore(for challengerId: String, newScore: Int, completion: ((Error?) -> Void)? = nil) {
        guard userIdChallenger == challengerId else {
            print("Erreur: cet utilisateur n'est pas le challenger de ce défi.")
            return
        }
        let ref = Database.database().reference().child("challenges").child(id)
        ref.updateChildValues(["scoreChallenger": newScore]) { error, _ in
            completion?(error)
            if error == nil { self.scoreChallenger = newScore }
        }
    }

    /// Assigne un challenger au défi
    func setChallenger(userId: String, userName: String, completion: ((Error?) -> Void)? = nil) {
        guard !userId.isEmpty else { return }
        let ref = Database.database().reference().child("challenges").child(id)
        ref.updateChildValues([
            "userIdChallenger": userId,
            "userNameChallenger": userName
        ]) { error, _ in
            completion?(error)
            if error == nil {
                self.userIdChallenger = userId
                self.userNameChallenger = userName
            }
        }
    }
}

