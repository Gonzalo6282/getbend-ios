

import UIKit
import Purchases
import MessageUI
import StoreKit
import UserNotifications

class SettingsViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var offerView: UIView!
    
    var save = UserDefaults.standard
    var tableContent: [Settings] = Settings.fetchSettings()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self
        
        userInterfaceConfiguration()
    }
    
    @IBAction func openOffer(_ sender: Any) {
        hapticFeedback()
        performSegue(withIdentifier: "user_not_subscribed", sender: self)
    }
    
    @IBAction func logOutButton(_ sender: Any) {
        hapticFeedback()
        save.set(nil, forKey: "setup_completed")
        save.synchronize()
        performSegue(withIdentifier: "go_to_setup", sender: self)
    }
    
    @IBAction func closeButtonAction(_ sender: Any) {
        hapticFeedback()
        Purchases.shared.purchaserInfo { (purchaserInfo, error) in
            if let e = error {
                print(e.localizedDescription)
            }
            
            if purchaserInfo?.entitlements["fullappaccess"]?.isActive == true {
                self.performSegue(withIdentifier: "go_to_app", sender: self)
            } else {
                self.performSegue(withIdentifier: "user_not_subscribed", sender: self)
            }
        }
    }
    
    func rateApp() {
        if let url = URL(string: appUrl){
            UIApplication.shared.open(url, options: [:], completionHandler: {(result) in
                if result {
                    print ("Success")
                } else {
                    print ("Failed")
                }
            })
        }
    }
    
    func showMailComposer() {
        guard MFMailComposeViewController.canSendMail() else {
            return
        }
        
        let composer = MFMailComposeViewController()
        composer.mailComposeDelegate = self
        composer.setToRecipients([contactEmail])
        composer.setSubject("StarsTell - Question")
        composer.setMessageBody("Hello!\n\nSubject:\n\nName:\n\nMessage:\n\n", isHTML: false)
        present(composer, animated: true)
    }
    
    func userInterfaceConfiguration() {
        offerView.layer.cornerRadius = offerView.frame.height/2
        offerView.layer.masksToBounds = true
        
        overrideUserInterfaceStyle = .light
    }
}

extension SettingsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tableContent.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "SettingsTableCell", for: indexPath) as! SettingsTableCell
        
        let content = tableContent[indexPath.row]
        cell.tableContent = content
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let indexPath = tableView.indexPathForSelectedRow!
        let currentCell = tableView.cellForRow(at: indexPath)! as! SettingsTableCell

        if indexPath.row == 0 {
            SKStoreReviewController.requestReview()
        } else if indexPath.row == 1 {
            showMailComposer()
        } else if indexPath.row == 2 {
            if let url = URL(string: privacyPolicyUrl) {
                UIApplication.shared.open(url)
            }
        } else if indexPath.row == 3 {
            if let url = URL(string: termsOfUseUrl) {
                UIApplication.shared.open(url)
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
}

extension SettingsViewController: MFMailComposeViewControllerDelegate {
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        
        if let _ = error {
            controller.dismiss(animated: true)
            return
        }
        switch result {
        case .cancelled:
            print("Cancelled")
        case .failed:
            print("Failed to send")
        case .saved:
            print("Saved")
        case .sent:
            print("Email Sent")
        }
        controller.dismiss(animated: true)
    }
}
