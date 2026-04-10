import Foundation
import CoreData

extension TodoTask {

    @nonobjc class func fetchRequest() -> NSFetchRequest<TodoTask> {
        NSFetchRequest<TodoTask>(entityName: "Task")
    }

    @NSManaged var title: String?
}
