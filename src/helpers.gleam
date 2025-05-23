import gleam/list
import gleam/order.{Lt, Eq, Gt}
import gleam/option.{None, Some}
import gleam/string
import types.{
  type Priority, type Task, type TaskStatus, Cancelled, Completed,
  type DateTime, High, InProgress, Low, Medium, Task, Todo, Urgent,
}

// Check if a task is completed
pub fn is_completed(task: Task) -> Bool {
  case task.status {
    Completed(_) -> True
    _ -> False
  }
}

// Check if a task is overdue
pub fn is_overdue(task: Task, current_time: DateTime) -> Bool {
  case task.due_date {
    None -> False
    Some(due) -> due.timestamp < current_time.timestamp && !is_completed(task)
  }
}

// Get priority as a number for sorting (higher number = higher priority)
pub fn priority_value(priority: Priority) -> Int {
  case priority {
    Low -> 1
    Medium -> 2
    High -> 3
    Urgent -> 4
  }
}

// Complete a task
pub fn complete_task(task: Task, completed_at: DateTime) -> Task {
  Task(..task, status: Completed(completed_at))
}

// Filter tasks by status
pub fn filter_by_status(tasks: List(Task), status: TaskStatus) -> List(Task) {
  list.filter(tasks, fn(task) {
    case task.status, status {
      Todo, Todo -> True
      InProgress, InProgress -> True
      Completed(_), Completed(_) -> True
      Cancelled(_), Cancelled(_) -> True
      _, _ -> False
    }
  })
}

// Get active tasks (not completed or cancelled)
pub fn active_tasks(tasks: List(Task)) -> List(Task) {
  list.filter(tasks, fn(task) {
    case task.status {
      Todo | InProgress -> True
      _ -> False
    }
  })
}

// Sort tasks by priority then by due date
pub fn sort_tasks(tasks: List(Task)) -> List(Task) {
  list.sort(tasks, fn(a, b) {
    let priority_cmp = priority_value(a.priority) - priority_value(b.priority)
    case priority_cmp {
      0 -> {
        // Same priority, sort by due date
        case a.due_date, b.due_date {
          None, None -> Eq
          None, Some(_) -> Lt
          Some(_), None -> Gt
          Some(due_a), Some(due_b) ->
            case due_a.timestamp - due_b.timestamp {
              difference if difference > 0 -> Gt
              difference if difference < 0 -> Lt
              _ -> Eq
            }
        }
      }
      x if x < 0 -> Gt
      _ -> Lt
    }
  })
}

// Search tasks by title or description
pub fn search_tasks(tasks: List(Task), query: String) -> List(Task) {
  let lower_query = string.lowercase(query)
  list.filter(tasks, fn(task) {
    let title_match = string.contains(string.lowercase(task.title), lower_query)
    let desc_match = case task.description {
      None -> False
      Some(desc) -> string.contains(string.lowercase(desc), lower_query)
    }
    title_match || desc_match
  })
}

// Get tasks for a specific project
pub fn tasks_for_project(tasks: List(Task), project_id: String) -> List(Task) {
  list.filter(tasks, fn(task) { task.project_id == Some(project_id) })
}

// Calculate total estimated time for a list of tasks (in minutes)
pub fn total_estimated_time(tasks: List(Task)) -> Int {
  list.fold(tasks, 0, fn(acc, task) {
    case task.estimated_minutes {
      None -> acc
      Some(minutes) -> acc + minutes
    }
  })
}
