
import Foundation

struct Settings {
    
    let settingsOption: String
    let imageName: String
    
    static func fetchSettings() -> [Settings] {

        let v1 = Settings(settingsOption: "Rate the app", imageName: "rate-image")
        
        let v2 = Settings(settingsOption: "Contact us", imageName: "contact-image")
        
        let v4 = Settings(settingsOption: "Privacy policy", imageName: "privacy-image")
        
        let v5 = Settings(settingsOption: "Terms of Use", imageName: "terms-image")
        
        return [v1, v2, v4, v5]
    }
}
