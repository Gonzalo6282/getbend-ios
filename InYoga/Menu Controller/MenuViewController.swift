//
//  ViewController.swift
//  InYoga
//
//  Created by Iurii Dolotov on 1.08.22.
//

import UIKit
import UserNotifications

class MenuViewController: UIViewController {
    
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var adviceBackgroundImageView: UIImageView!
    @IBOutlet weak var quoteLabel: UILabel!
    @IBOutlet weak var premiumView: UIView!
    @IBOutlet weak var largePremiumButton: UIButton!
    @IBOutlet weak var giftOfferImage: UIImageView!
    @IBOutlet weak var offerLabel: UILabel!
    @IBOutlet weak var openButton: UIButton!
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var tableView: UITableView!
    
    var imageArray = ["advice-red-background-image", "advice-background-image", "advice-purple-background-image"]
    
    var collectionConten: [Collection] = Collection.fetchCollection()
    var viewModel = ViewModel()
    private var refreshControl = UIRefreshControl()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        collectionView?.dataSource = self
        collectionView?.delegate = self
        tableView.dataSource = self
        tableView.delegate = self
        
        refreshTable()
        tableView.centerInColumn()
        
        #if DEBUG
        if !DebugScreens.isScreenshotMode { notifications() }
        #else
        notifications()
        #endif
        userInterfaceConfiguration()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        Premium.check { isPremium in
            if isPremium {
                self.premiumView.isHidden = true
                self.largePremiumButton.isHidden = true
                self.giftOfferImage.isHidden = true
                self.offerLabel.isHidden = true
                self.openButton.isHidden = true
            }
        }
    }
    
    @objc private func refreshTable() {
        viewModel.requestJsonFeedAPI { (title) in
            DispatchQueue.main.async {
                self.tableView.reloadData()
                self.refreshControl.endRefreshing()
                if let title = title {
                    self.navigationItem.title = title
                }
            }
        }
    }
    
    @IBAction func openSettings(_ sender: Any) {
        hapticFeedback()
        presentGetBendSettings(
            onUpgrade: { [weak self] in
                guard let self else { return }
                self.performSegue(withIdentifier: "user_not_subscribed", sender: self)
            },
            onEditProfile: { [weak self] in
                // As in 1.0's "Edit profile": run the setup questions again.
                Constants.save.set(nil, forKey: "setup_completed")
                self?.view.window?.rootViewController = UIStoryboard(name: "Main", bundle: nil).instantiateInitialViewController()
            }
        )
    }
    
    @IBAction func openOffferSubscription(_ sender: Any) {
        hapticFeedback()
        Constants.isOfferPressed = true
        performSegue(withIdentifier: "user_not_subscribed", sender: self)
    }
    
    func showPurchaseAlert() {
        let alert = MyAlertViewController(
            title: "Whoops:(",
            message: "This exercise is included in the Premium version",
            imageName: "diamond-image")
        
        alert.addAction(title: "OK", style: .default)
        alert.addAction(title: "GET PREMIUM", style: .cancel, handler: { action in
            self.performSegue(withIdentifier: "user_not_subscribed", sender: self)
        })
        
        present(alert, animated: true, completion: nil)
    }
    
    @IBAction func shareQuote(_ sender: Any) {
        hapticFeedback()
        
        let text = "\(quoteLabel.text ?? "InYoga app")\n\nSent from InYoga app: \(appUrl)"
        let shareAll = [text] as [Any]
        let activityViewController = UIActivityViewController(activityItems: shareAll, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view
        self.present(activityViewController, animated: true, completion: nil)
    }
    
    func notifications() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound], completionHandler: {didAllow, error in})
        let content = UNMutableNotificationContent()
        
        content.title = "Your plan is ready!"
        content.body = "\(quotesArray.randomElement() ?? "I believe in the impossible because no one else does🔥")"
        content.badge = 1
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 43200, repeats: false)
        let request = UNNotificationRequest(identifier: "SimplifiedIOSNotification", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }
    
    func userInterfaceConfiguration() {
        adviceBackgroundImageView.image = UIImage(named: imageArray.randomElement()!)
        quoteLabel.text = quotesArray.randomElement()!
        
        if Constants.save.value(forKey: "name-saved") == nil {
            nameLabel.text = "Guest user"
        } else {
            nameLabel.text = "Hi, \(Constants.save.string(forKey: "name")!)👋"
        }
        
        overrideUserInterfaceStyle = .light
    }
}

extension MenuViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numberOfRows()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "TableCell") as! TableCell
        cell.jsonModel = viewModel.data(forRowAt: indexPath)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        hapticFeedback()
        
        let indexPath = tableView.indexPathForSelectedRow!
        let currentCell = tableView.cellForRow(at: indexPath)! as! TableCell
        
        Constants.isOnline = true
        
        Constants.videoPass = (currentCell.jsonModel?.videoUrl!)!
        Constants.titleCaptionPass = (currentCell.jsonModel?.title!)!
        Constants.subtitleCaptionPass = (currentCell.jsonModel?.shortDescription!)!
        Constants.descriptionPass = (currentCell.jsonModel?.description!)!
        Constants.imagePass = (currentCell.jsonModel?.image!)!
        Constants.backgroundImagePass = (currentCell.jsonModel?.backgroundImage!)!
        Constants.exerciseTimePass = (currentCell.jsonModel?.duration!)!
        
        Premium.check { isPremium in
            if isPremium {
                self.performSegue(withIdentifier: "go_to_description", sender: self)
            } else {
                if indexPath.row > 0 {
                    self.showPurchaseAlert()
                } else {
                    self.performSegue(withIdentifier: "go_to_description", sender: self)
                }
            }
        }
        
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 190
    }
}

extension MenuViewController : UICollectionViewDelegate {
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
    }
}

extension MenuViewController : UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return collectionConten.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CollectionCell", for: indexPath) as! CollectionCell
        
        let post = collectionConten[indexPath.row]
        cell.collectionContent = post
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        hapticFeedback()
        
        let indexPath = collectionView.indexPathsForSelectedItems?.first
        let cell = collectionView.cellForItem(at: indexPath!)! as! CollectionCell
        
        Constants.isOnline = false
        
        Constants.videoPass = cell.collectionContent.videoUrl
        Constants.titleCaptionPass = cell.collectionContent.programName
        Constants.subtitleCaptionPass = cell.collectionContent.shortDescription
        Constants.descriptionPass = cell.collectionContent.description
        Constants.backgroundImagePass = AppImages.asset(cell.collectionContent.descriptionImage)
        
        Premium.check { isPremium in
            if isPremium {
                self.performSegue(withIdentifier: "go_to_description", sender: self)
            } else {
                if indexPath!.row > 0 {
                    self.showPurchaseAlert()
                } else {
                    self.performSegue(withIdentifier: "go_to_description", sender: self)
                }
            }
        }
    }
}


