//
//  OnlineViewController.swift
//  InYoga
//
//  Created by Iurii Dolotov on 5.08.22.
//

import UIKit
import WebKit
import MediaPlayer

struct Response: Codable {
  let streamID: String
}

class OnlineViewController: UIViewController, WKNavigationDelegate, UIScrollViewDelegate {
    
    @IBOutlet weak var messageView: UIView!
    @IBOutlet weak var premiumView: UIView!
    @IBOutlet weak var chatView: WKWebView!
    @IBOutlet var streamView: WKWebView!
    
    var responseStreamID = String()
    var customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_12) AppleWebKit/602.1.50 (KHTML, like Gecko) Version/10.0 Safari/602.1.50"

    override func viewDidLoad() {
        super.viewDidLoad()
        
        chatView.isOpaque = false
        chatView.backgroundColor = UIColor.clear
        
        self.chatView.scrollView.delegate = self
        chatView.navigationDelegate = self
        
        chatView.scrollView.bounces = false
        streamView.scrollView.bounces = false
        
        self.chatView.customUserAgent = customUserAgent
        self.streamView.customUserAgent = customUserAgent
        userInterfaceConfiguration()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        fetchContent()
        
        Premium.check { isPremium in
            if isPremium {
                self.premiumView.isHidden = true
            } else {
                self.premiumView.isHidden = false
            }
        }
    }
    
    // LIVE CLASSES ARE OFF (GetBend 1.1): the Online tab is hidden in
    // MainTabBarController. To switch them back on, remove the line there that
    // hides the tab and uncomment the original code below (YouTube Live stream
    // and chat; the stream ID comes from stream.json on the server).
    func fetchContent() {}

//     func fetchContent() {
//         if let url = URL(string: Constants.jsonStreamURL) {
//            URLSession.shared.dataTask(with: url) { data, response, error in
//               if let data = data {
//                   do {
//                      let response = try JSONDecoder().decode(Response.self, from: data)
                      
//                       if response.streamID == "EMPTY" {
//                           DispatchQueue.main.async {
//                               Premium.check { isPremium in
//                                   if isPremium {
//                                       self.messageView.isHidden = false
//                                   } else {
//                                       self.messageView.isHidden = true
//                                   }
//                               }
//                           }
//                       } else {
//                           DispatchQueue.main.async {
//                               self.messageView.isHidden = true
                              
//                               //CHAT
//                               let url = URL(string: "https://youtube.com/live_chat?is_popout=1&v=\(response.streamID)")
//                               let request = URLRequest(url: url!)
//                               self.chatView.load(request)
                              
//                               //STREAM
//                               let streamUrl = URL(string: "https://www.youtube.com/embed/\(response.streamID)?feature=player_detailpage&playsinline=1")
//                               let streamRequest = URLRequest(url: streamUrl!)
//                               self.streamView.load(streamRequest)
                              
//                               self.streamView.configuration.allowsInlineMediaPlayback = true
//                               self.streamView.configuration.mediaTypesRequiringUserActionForPlayback = .video
//                           }
//                       }
 
//                   } catch let error {
//                      print(error)
//                   }
//                }
//            }.resume()
//         }
//     }
    
    func scrollViewWillBeginZooming(_ scrollView: UIScrollView, with view: UIView?) {
        scrollView.pinchGestureRecognizer?.isEnabled = true
    }
    
    @IBAction func airPlayButton(_ sender: Any) {
        hapticFeedback()
        showAirplay()
    }
    
    func showAirplay() {
        let rect = CGRect(x: -100, y: 0, width: 0, height: 0)
        let airplayVolume = MPVolumeView(frame: rect)
        airplayVolume.showsVolumeSlider = false
        self.view.addSubview(airplayVolume)
        for view: UIView in airplayVolume.subviews {
            if let button = view as? UIButton {
                button.sendActions(for: .touchUpInside)
                break
            }
        }
        airplayVolume.removeFromSuperview()
    }
    
    func userInterfaceConfiguration() {
        overrideUserInterfaceStyle = .light
        UIApplication.shared.isIdleTimerDisabled = true
    }
    
}
