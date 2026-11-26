

import UIKit
import CoreData

class RecordsViewController: UIViewController {
    
    @IBOutlet weak var messageView: UIView!
    @IBOutlet weak var tableView: UITableView!
    
    var dataApp = [DataApp]()
    var managedObjextContext: NSManagedObjectContext!
    var recordsArray: [CGFloat]! = []

    override func viewDidLoad() {
        super.viewDidLoad()

        managedObjextContext = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
        loadData()
        
        tableView.dataSource = self
        tableView.delegate = self
        
        userInterfaceConfiguration()
    }

    override func viewWillAppear(_ animated: Bool) {
        checkCoreData()
    }
    
    func loadData(){
        let dataRequest: NSFetchRequest<DataApp> = DataApp.fetchRequest()
        
        do {
            dataApp = try managedObjextContext.fetch(dataRequest).reversed()
            self.tableView.reloadData()
        } catch {
            print("Could not load data from database \(error.localizedDescription)")
        }
    }
    
    func checkCoreData() {
        if dataApp.count == 0 {
            print("CORE DATA IS EMPTY")
            messageView.isHidden = false
        } else {
            print("CORE DATA IS NOT EMPTY")
            messageView.isHidden = true
        }
    }
    
    func userInterfaceConfiguration() {
        overrideUserInterfaceStyle = .light
    }
}

extension RecordsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataApp.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "RecordsCell", for: indexPath) as! RecordsCell
        let coreDataItem = dataApp[indexPath.row]
        
        cell.statusLabel.text = coreDataItem.status
        cell.exerciseLabel.text = coreDataItem.exerciseName
        cell.durationLabel.text = coreDataItem.exerciseDuration
        cell.datelabel.text = coreDataItem.currentDate
        cell.exerciseLevelLabel.text = coreDataItem.exerciseLevel
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 135
    }
}
