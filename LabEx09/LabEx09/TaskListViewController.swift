import UIKit
import CoreData

class TaskListViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!

    private var tasks: [TodoTask] = []
    private let cellReuseIdentifier = "TaskCell"

    private var context: NSManagedObjectContext {
        AppDelegate.shared.persistentContainer.viewContext
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "My Tasks"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: cellReuseIdentifier)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadTasks()
    }

    private func reloadTasks() {
        let request: NSFetchRequest<TodoTask> = TodoTask.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
        do {
            tasks = try context.fetch(request)
        } catch {
            tasks = []
        }
        tableView.reloadData()
    }

    private func deleteTask(at indexPath: IndexPath) {
        let task = tasks[indexPath.row]
        context.delete(task)
        do {
            try context.save()
            tasks.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
        } catch {
            reloadTasks()
        }
    }

    private func editTask(_ task: TodoTask) {
        let alert = UIAlertController(title: "Edit Task", message: nil, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.text = task.title
            textField.placeholder = "Task name"
            textField.autocapitalizationType = .sentences
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            guard let self = self else { return }
            let text = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !text.isEmpty else {
                self.showAlert(title: "Invalid input", message: "Task name cannot be empty.")
                return
            }
            task.title = text
            do {
                try self.context.save()
                self.reloadTasks()
            } catch {
                self.showAlert(title: "Invalid input", message: "Could not update the task.")
            }
        })
        present(alert, animated: true)
    }
}

extension TaskListViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tasks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellReuseIdentifier, for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = tasks[indexPath.row].title
        cell.contentConfiguration = content
        return cell
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            self?.deleteTask(at: indexPath)
            done(true)
        }
        let editAction = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, done in
            guard let self = self else {
                done(false)
                return
            }
            self.editTask(self.tasks[indexPath.row])
            done(true)
        }
        editAction.backgroundColor = .systemBlue
        return UISwipeActionsConfiguration(actions: [deleteAction, editAction])
    }
}
