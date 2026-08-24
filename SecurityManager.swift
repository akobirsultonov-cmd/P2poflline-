import Foundation
import LocalAuthentication

enum SecurityManager {
    static func authenticateFaceID(completion: @escaping (Bool) -> Void) {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            completion(false)
            return
        }
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics,
                               localizedReason: "Открыть P2P Offline Pro") { success, _ in
            DispatchQueue.main.async { completion(success) }
        }
    }
}
