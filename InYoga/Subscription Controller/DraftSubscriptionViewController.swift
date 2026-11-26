

import UIKit
import Purchases

class DraftSubscriptionViewController: UIViewController {
    
    @IBOutlet weak var monthlyCheckImageView: UIImageView!
    @IBOutlet weak var monthlyPriceLabel: UILabel!
    @IBOutlet weak var monthlyView: UIView!
    
    @IBOutlet weak var annuallyCheckImageView: UIImageView!
    @IBOutlet weak var annuallyPriceLabel: UILabel!
    @IBOutlet weak var annuallyView: UIView!
    
    @IBOutlet weak var subscriptionImage: UIImageView!
    @IBOutlet weak var goPremiumButton: UIButton!
    @IBOutlet weak var restorePurchasesButton: UIButton!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    
    var imagesArray = ["gift-image", "premium-image", "premium-two-image", "premium-three-image"]
    
    var secondsRemaining = 3
    var packagesAvailableForPurchase = [Purchases.Package]()
    
    var subscriptionIndex = Int()
    var isMonthlySelected = false
    var isAnnuallySelected = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        fetchProducts()
        setupUserInterface()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        UIView.animate(withDuration: 1.0, delay: 0, options: [.autoreverse, .repeat, .allowUserInteraction], animations: {
            self.goPremiumButton.transform = CGAffineTransform(scaleX: 1.02, y: 1.02) }, completion: nil)
    }
    
    func fetchProducts() {
        let locale = Locale.current
        let currencySymbol = locale.currencySymbol!
        
        Purchases.shared.offerings { (offerings, error) in
            if let offerings = offerings {
                let offer = offerings.current
                let packages = offer?.availablePackages
                
                guard packages != nil else {
                    return
                }
                
                let packageMonthly = packages![0]
                let packageAnnual = packages![1]
                                
                self.packagesAvailableForPurchase.append(packageMonthly)
                self.packagesAvailableForPurchase.append(packageAnnual)
                                
                let productMonthly = packageMonthly.product
                let productAnnual = packageAnnual.product
                                
                let priceMonthly = productMonthly.price
                let priceAnnual = productAnnual.price
                
                self.monthlyPriceLabel.text = "\(priceMonthly)\(currencySymbol)"
                self.annuallyPriceLabel.text = "\(priceAnnual)\(currencySymbol)"
                
                //self.goPremiumButton.isHidden = false
         
                self.goPremiumButton.addTarget(self, action: #selector(self.goPremiumButtonTapped), for: .touchUpInside)
                self.restorePurchasesButton.addTarget(self, action: #selector(self.restorePurchasesButtonTapped), for: .touchUpInside)
            }
        }
    }
    
    @IBAction func monthlySubscriptionSelected(_ sender: Any) {
        hapticFeedback()
        
        subscriptionIndex = 0
        isAnnuallySelected = false
        isMonthlySelected = true
        
        monthlyView.clipsToBounds = true
        monthlyView.layer.borderWidth = 3
        monthlyView.layer.borderColor = UIColor(hex: "3E8CF7").cgColor
        monthlyView.backgroundColor = UIColor(hex: "D6E0F7")
        monthlyCheckImageView.image = UIImage(named: "selected-subscription-image")
        
        annuallyView.clipsToBounds = true
        annuallyView.layer.borderWidth = 0
        annuallyView.borderColor = UIColor(hex: "ffffff")
        annuallyView.backgroundColor = UIColor(hex: "ffffff")
        annuallyView.layer.borderColor = UIColor.white.cgColor
        annuallyView.layer.shadowColor = UIColor.black.cgColor
        annuallyView.layer.shadowOffset = CGSize(width: 0, height: 0)
        annuallyView.layer.shadowRadius = 8
        annuallyView.layer.shadowOpacity = 0.15
        annuallyView.layer.masksToBounds = false
        
        annuallyCheckImageView.image = UIImage(named: "unselected-subscription-image")
    }
    
    @IBAction func annualSubscriptionSelected(_ sender: Any) {
        hapticFeedback()
        
        subscriptionIndex = 1
        
        annuallyView.clipsToBounds = true
        annuallyView.layer.borderWidth = 3
        annuallyView.layer.borderColor = UIColor(hex: "3E8CF7").cgColor
        annuallyView.backgroundColor = UIColor(hex: "D6E0F7")
        annuallyCheckImageView.image = UIImage(named: "selected-subscription-image")
        
        monthlyView.clipsToBounds = true
        monthlyView.layer.borderWidth = 0
        monthlyView.borderColor = UIColor(hex: "ffffff")
        monthlyView.backgroundColor = UIColor(hex: "ffffff")
        monthlyView.layer.borderColor = UIColor.white.cgColor
        monthlyView.layer.shadowColor = UIColor.black.cgColor
        monthlyView.layer.shadowOffset = CGSize(width: 0, height: 0)
        monthlyView.layer.shadowRadius = 8
        monthlyView.layer.shadowOpacity = 0.15
        monthlyView.layer.masksToBounds = false
        
        monthlyCheckImageView.image = UIImage(named: "unselected-subscription-image")
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        hapticFeedback()
        performSegue(withIdentifier: "go_to_app", sender: self)
    }
    
    @IBAction func openPrivacy(_ sender: Any) {
        hapticFeedback()
        if let url = URL(string: privacyPolicyUrl) {
            UIApplication.shared.open(url)
        }
    }
    
    @IBAction func openTermsOfUse(_ sender: Any) {
        hapticFeedback()
        if let url = URL(string: termsOfUseUrl) {
            UIApplication.shared.open(url)
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        Constants.isOfferPressed = false
    }
    
    func setupUserInterface() {
        subscriptionIndex = 1
        
        subscriptionImage.image = UIImage(named: imagesArray.randomElement()!)
        
        monthlyView.layer.cornerRadius = 14
        annuallyView.layer.cornerRadius = 14
        
        if isAnnuallySelected == true {
            annuallyView.clipsToBounds = true
            annuallyView.layer.borderWidth = 3
            annuallyView.layer.borderColor = UIColor(hex: "3E8CF7").cgColor
            annuallyView.backgroundColor = UIColor(hex: "D6E0F7")
            annuallyCheckImageView.image = UIImage(named: "selected-subscription-image")
        } else {
            monthlyView.clipsToBounds = true
            monthlyView.layer.borderWidth = 0
            monthlyView.borderColor = UIColor(hex: "ffffff")
            monthlyView.layer.borderColor = UIColor.white.cgColor
            monthlyView.layer.shadowColor = UIColor.black.cgColor
            monthlyView.layer.shadowOffset = CGSize(width: 0, height: 0)
            monthlyView.layer.shadowRadius = 8
            monthlyView.layer.shadowOpacity = 0.15
            monthlyView.layer.masksToBounds = false
            
            monthlyCheckImageView.image = UIImage(named: "unselected-subscription-image")
        }
        
        goPremiumButton.layer.cornerRadius = goPremiumButton.frame.height/2
        goPremiumButton.layer.masksToBounds = true
        
        backButton.isHidden = true
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { (Timer) in
            if self.secondsRemaining > 0 {
                print ("\(self.secondsRemaining) seconds")
                self.secondsRemaining -= 1
                self.timerLabel.text = "\(self.secondsRemaining)"
            } else {
                Timer.invalidate()
                self.backButton.isHidden = false
                self.timerLabel.isHidden = true
            }
        }
        
        goPremiumButton.setTitle("Subscribe", for: .normal)
        
        overrideUserInterfaceStyle = .light
    }
    
    @objc func goPremiumButtonTapped(sender:UIButton) {
        Purchases.shared.offerings { (offerings, error) in
            if let offerings = offerings {
                let offer = offerings.current
                let packages = offer?.availablePackages
                
                guard packages != nil else {
                    return
                }
                
                let package = packages![self.subscriptionIndex]
                
                self.packagesAvailableForPurchase.append(package)
            }
        }
        
        let package = self.packagesAvailableForPurchase[subscriptionIndex]
        
        Purchases.shared.purchasePackage(package) { (transaction, purchaserInfo, error, userCancelled) in
            if purchaserInfo?.entitlements["fullappaccess"]?.isActive == true {
                self.dismiss(animated: true, completion: nil)
            }
        }
        
        hapticFeedback()
    }
    
    @objc func restorePurchasesButtonTapped(sender:UIBarButtonItem) {
        Purchases.shared.restoreTransactions { (purchaserInfo, error) in
            if let e = error {
                print("RESTORE ERROR: - \(e.localizedDescription)")
            }
            
            let package = self.packagesAvailableForPurchase[sender.tag]
            
            Purchases.shared.purchasePackage(package) { (transaction, purchaserInfo, error, userCancelled) in
                if purchaserInfo?.entitlements["fullappaccess"]?.isActive == true {
                    self.dismiss(animated: true, completion: nil)
                }
            }
            
        }
        hapticFeedback()
    }
}
