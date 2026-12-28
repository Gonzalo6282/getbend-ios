

import UIKit
import SlicePurchases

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
    private var plans: [PurchaseManager.Plan] = []
    private var isBuying = false
    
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
        goPremiumButton.addTarget(self, action: #selector(goPremiumButtonTapped), for: .touchUpInside)
        restorePurchasesButton.addTarget(self, action: #selector(restorePurchasesButtonTapped), for: .touchUpInside)
        Task { @MainActor in
            let manager = PurchaseManager.shared
            if manager.plans.isEmpty { await manager.loadPlans() }
            plans = manager.plans
            if let monthly = plan(for: 0) { monthlyPriceLabel.text = monthly.price }
            if let annual = plan(for: 1) { annuallyPriceLabel.text = annual.price }
            updateButtonTitle()
        }
    }

    /// 0 = monthly card, 1 = annual card (the paywall's two cards).
    private func plan(for index: Int) -> PurchaseManager.Plan? {
        let period: PurchaseManager.Plan.Period = index == 0 ? .month : .year
        return plans.first { $0.period == period } ?? (plans.indices.contains(index) ? plans[index] : nil)
    }

    /// "Start 3-day free trial" when the selected plan has a trial, otherwise "Subscribe".
    private func updateButtonTitle() {
        if let days = plan(for: subscriptionIndex)?.trialDays, days > 0 {
            goPremiumButton.setTitle("Start \(days)-day free trial", for: .normal)
        } else {
            goPremiumButton.setTitle("Subscribe", for: .normal)
        }
    }

    @IBAction func monthlySubscriptionSelected(_ sender: Any) {
        hapticFeedback()
        
        subscriptionIndex = 0
        updateButtonTitle()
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
        updateButtonTitle()
        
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
        
        subscriptionImage.image = UIImage(named: AppImages.asset(imagesArray.randomElement()!))
        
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
        
        // No countdown: the X shows straight away, faded and inactive,
        // and becomes dark and tappable after 3 seconds.
        timerLabel.isHidden = true
        backButton.isHidden = false
        backButton.isEnabled = false
        backButton.alpha = 0.25
        backButton.accessibilityLabel = "Close"
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(secondsRemaining)) { [weak self] in
            guard let self else { return }
            self.backButton.isEnabled = true
            UIView.animate(withDuration: 0.3) { self.backButton.alpha = 1 }
        }
        
        updateButtonTitle()
        
        overrideUserInterfaceStyle = .light
    }
    
    @objc func goPremiumButtonTapped(sender: UIButton) {
        hapticFeedback()
        guard !isBuying, let plan = plan(for: subscriptionIndex) else { return }
        isBuying = true
        Task { @MainActor in
            let outcome = await PurchaseManager.shared.purchase(plan)
            isBuying = false
            switch outcome {
            case .purchased:
                WatchSync.shared.sendProgress()
                dismiss(animated: true, completion: nil)
            case .failed(let message):
                showMessage(title: "Purchase failed", message: message)
            case .cancelled, .pending:
                break
            }
        }
    }

    /// Restores earlier purchases only (1.0 bought the monthly plan again here).
    @objc func restorePurchasesButtonTapped(sender: UIButton) {
        hapticFeedback()
        Task { @MainActor in
            if await PurchaseManager.shared.restore() {
                WatchSync.shared.sendProgress()
                dismiss(animated: true, completion: nil)
            } else {
                showMessage(title: "Restore purchases", message: "No active subscription was found for this Apple ID.")
            }
        }
    }

    private func showMessage(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
