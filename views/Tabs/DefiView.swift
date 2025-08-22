import SwiftUI
import FirebaseDatabase

struct DefiView: View {
    @State private var auth = AuthService.shared
    @State private var db = DataBaseService.shared
    
    @State private var newChallengerEmail: String = ""
    @State private var errorMessage: String? = nil
    @State private var navigateToGame = false
    @State private var currentChallenge: Challenge?

    // Calcul des listes avant Form
    var receivedChallenges: [Challenge] {
        db.challenges.filter {
            $0.userIdChallenger == auth.user?.uid &&
            $0.userIdOwner != auth.user?.uid &&
            !$0.isOpen
        }
    }
    
    var doneChallenges: [Challenge] {
        db.challenges.filter {
            $0.userIdChallenger == auth.user?.uid &&
            $0.isOpen
        }
    }
    
    var sentChallenges: [Challenge] {
        db.challenges.filter {
            $0.userIdOwner == auth.user?.uid
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                // Section 1: Défis reçus
                 defirecu
                // Section 2: Défis faits
               
                 defiFaith
                // Section 3: Ajouter un nouveau défi
                  addDefi
                
                // Section 4: Défis envoyés
                 defiSend
            }
            .navigationTitle("Mes Défis")
            // Navigation automatique vers GameView
            .navigationDestination(isPresented: $navigateToGame) {
                if let challenge = currentChallenge {
                    GameView(challenge: challenge)
                }
            }
        }
    }
    
    var defiSend: some View {
        Section(header: Text("Défis envoyés")) {
            if sentChallenges.isEmpty {
                Text("Aucun défi envoyé").foregroundColor(.secondary)
            } else {
                ForEach(sentChallenges) { challenge in
                    VStack(alignment: .leading) {
                        Text("À: \(challenge.userNameChallenger ?? "Non assigné")")
                        Text("Score créateur: \(challenge.scoreOwner)")
                        Text("Score challenger: \(challenge.scoreChallenger)")
                        Text("Ouvert: \(challenge.isOpen ? "Oui" : "Non")")
                    }
                }
            }
        }.foregroundColor(.green).font(.callout)
    }
    var addDefi: some View {
        Section(header: Text("Ajouter un nouveau défi")) {
            TextField("Nom de l’utilisateur", text: $newChallengerEmail)
                .autocapitalization(.none)
            
            if let error = errorMessage {
                Text(error).foregroundColor(.red).font(.footnote)
            }
            
            Button("Envoyer le défi") {
                sendChallenge()
            }
        }.foregroundColor(.blue).font(.callout)
    }
     var defiFaith:some View {
         Section(header: Text("Défis faits")) {
             if doneChallenges.isEmpty {
                 Text("Aucun défi fait").foregroundColor(.secondary)
             } else {
                 ForEach(doneChallenges) { challenge in
                     VStack(alignment: .leading) {
                         Text("De: \(challenge.userNameOwner)")
                         Text("Score du créateur: \(challenge.scoreOwner)")
                         Text("Votre score: \(challenge.scoreChallenger)")
                         Text(challenge.scoreChallenger > challenge.scoreOwner ? "Vous avez gagné!" : "Vous avez perdu...")
                                .foregroundColor(challenge.scoreChallenger > challenge.scoreOwner ? .green : .red)
                                .bold()
                     }
                 }
             }
         }.foregroundColor(.green).font(.callout)
    }
    
    var defirecu:some View {
        Section(header: Text("Défis reçus")) {
            if receivedChallenges.isEmpty {
                Text("Aucun défi reçu").foregroundColor(.secondary)
            } else {
                ForEach(receivedChallenges) { challenge in
                    Button {
                        // Ouvre GameView pour le défi reçu
                        currentChallenge = challenge
                        navigateToGame = true
                    } label: {
                        VStack(alignment: .leading) {
                            Text("De: \(challenge.userNameOwner)")
                            Text("Score du créateur: \(challenge.scoreOwner)")
                        }
                    }
                }
            }
        }.foregroundColor(.red).font(.callout)
        
    }
    private func sendChallenge() {
        guard let currentUser = auth.user,
              !newChallengerEmail.isEmpty else {
            errorMessage = "Veuillez saisir un nom d’utilisateur valide"
            return
        }
        
        let usersRef = Database.database().reference().child("users")
        
        usersRef.queryOrdered(byChild: "email")
            .queryEqual(toValue: newChallengerEmail)
            .observeSingleEvent(of: .value) { snapshot in
                guard snapshot.exists(),
                      let userSnapshot = snapshot.children.allObjects.first as? DataSnapshot,
                      let dict = userSnapshot.value as? [String: Any],
                      let challengerId = dict["uid"] as? String else {
                    errorMessage = "Utilisateur non trouvé"
                    return
                }
                
                let challenge = Challenge(
                    id: UUID().uuidString,
                    userIdOwner: currentUser.uid,
                    userNameOwner: currentUser.email ?? "Unknown",
                    userIdChallenger: challengerId,
                    userNameChallenger: newChallengerEmail,
                    scoreOwner: 0,
                    scoreChallenger: 0,
                    isOpen: false
                )
                
                db.addChallenge(challenge)
                errorMessage = nil
                newChallengerEmail = ""
                
                // Navigation directe vers GameView
                currentChallenge = challenge
                navigateToGame = true
            }
    }
}

#Preview {
    DefiView()
}
