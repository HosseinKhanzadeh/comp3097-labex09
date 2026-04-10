import UIKit
import CoreData

class AddTaskViewController: UIViewController {

    @IBOutlet weak var taskNameTextField: UITextField!
    @IBOutlet weak var saveTaskButton: UIButton!
    @IBOutlet weak var viewTaskListButton: UIButton!

    private var context: NSManagedObjectContext {
        AppDelegate.shared.persistentContainer.viewContext
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Add Task"
        taskNameTextField.placeholder = "Task name"
    }

    @IBAction func saveTaskTapped(_ sender: UIButton) {
        let trimmed = taskNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else {
            showAlert(title: "Invalid input", message: "Please enter a task name.")
            return
        }

        let newTask = TodoTask(context: context)
        newTask.title = trimmed

        do {
            try context.save()
            taskNameTextField.text = ""
        } catch {
            showAlert(title: "Invalid input", message: "Could not save the task.")
        }
    }

    @IBAction func viewTaskListTapped(_ sender: UIButton) {
        performSegue(withIdentifier: "ShowTaskList", sender: self)
    }
}
