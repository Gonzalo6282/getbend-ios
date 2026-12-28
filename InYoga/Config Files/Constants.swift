

import Foundation

struct Constants {
    
    //---IMPORTANT CONSTANTS (DO NOT CHANGE)---//

    static var save = UserDefaults.standard

    static var videoPass = String()
    static var titleCaptionPass = String()
    static var subtitleCaptionPass = String()
    static var descriptionPass = String()
    static var exerciseTimePass = String()
    static var exerciseLevelPass = String()
    static var articleTextPass = String()
    static var imagePass = String()
    static var backgroundImagePass = String()
    static var workoutLevel = String()
    
    static var isOnline = Bool()
    static var isOfferPressed = false

    // Live App Store list (the old videos). Switch back to this line to revert:
    // static let jsonYogaURL =  "https://vpn.getbend.co.uk/yoga.json"
    // Test list with Micah's videos, pictures and real lengths (a separate file, so the live app is untouched):
    static let jsonYogaURL =  "https://vpn.getbend.co.uk/yoga-micah.json"
    static let jsonStreamURL = "https://vpn.getbend.co.uk/stream.json"
    
    static let jsonKeyRow = "rows"
    static let jsonKeyTitle = "title"
    
    static let placeholderImage = "placeholder-image"
    
    static let emptyText = ""
    
    //---IMPORTANT CONSTANTS (DO NOT CHANGE)---//
}
