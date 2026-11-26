
import UIKit
import CoreData
import SliceAnalytics

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        UITabBar.appearance().unselectedItemTintColor = UIColor(hexString: "#c6c6c6")

        // Firebase (Analytics + Crashlytics, behind consent) starts first; push and purchases use it.
        AppAnalytics.shared.configure(AnalyticsConfig(consentKey: "analyticsEnabled", consentPolicy: .askInEuropeOnly))
        Premium.configure()
        PushNotifications.shared.configure(application: application)
        #if DEBUG
        DebugScreens.seedDemoProgress()
        #endif
        importLegacyHistory()
        WatchSync.shared.activate()
        LiveWorkout.shared.start()
        #if DEBUG
        // Layout screenshots (-screen) skip the permission alert.
        if DebugScreens.requested == nil { PushNotifications.shared.requestPermission() }
        #else
        PushNotifications.shared.requestPermission()
        #endif
        return true
    }

    /// GetBend 1.0 kept finished sessions in Core Data (Records tab);
    /// copy them into the session log once, so Progress shows them.
    private func importLegacyHistory() {
        let store = ProgressStore()
        guard !store.defaults.bool(forKey: "sessionLogImportedLegacy") else { return }
        let request: NSFetchRequest<DataApp> = DataApp.fetchRequest()
        let records = (try? persistentContainer.viewContext.fetch(request)) ?? []
        store.importLegacy(records.map {
            (date: $0.currentDate ?? "", name: $0.exerciseName ?? "Workout",
             duration: $0.exerciseDuration ?? "", level: $0.exerciseLevel)
        })
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        PushNotifications.shared.didRegister(deviceToken: deviceToken)
    }

    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        // iPhone: portrait, as in 1.0. iPad: any way round (stands and cases are often landscape).
        return UIDevice.isPad ? .all : .portrait
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        self.saveContext()
    }
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "DataApp")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
}
