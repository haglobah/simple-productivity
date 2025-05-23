// src/main.gleam
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import lustre
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import lustre/event
import types.{type Task, type Project, type TaskStatus, type Priority, Cancelled,
                  Task, Project, Todo, InProgress, Completed, DateTime,
                  Low, Medium, High, Urgent}
import helpers

// Application Model
pub type Model {
  Model(
    tasks: List(Task),
    projects: List(Project),
    new_task_title: String,
    selected_project: Option(String),
    search_query: String,
    current_filter: TaskFilter,
  )
}

pub type TaskFilter {
  All
  Active
  CompletedFilter
}

// Messages for updates
pub type Msg {
  AddTask
  UpdateNewTaskTitle(String)
  ToggleTaskComplete(String)  // task id
  DeleteTask(String)
  UpdateSearchQuery(String)
  SetFilter(TaskFilter)
  SelectProject(Option(String))
}

// Initialize with some sample data
pub fn init(_flags) -> Model {
  let sample_tasks = [
    Task(
      id: "1",
      title: "Learn Gleam basics",
      description: Some("Go through the language tour"),
      status: Completed(DateTime(1640000000)),
      priority: High,
      created_at: DateTime(1639000000),
      due_date: None,
      recurrence: types.None,
      tags: ["learning", "gleam"],
      project_id: Some("proj1"),
      estimated_minutes: Some(120),
      actual_minutes: 90,
    ),
    Task(
      id: "2",
      title: "Build todo app",
      description: Some("Create a productivity app with sync"),
      status: InProgress,
      priority: Urgent,
      created_at: DateTime(1640100000),
      due_date: Some(DateTime(1641000000)),
      recurrence: types.None,
      tags: ["development", "gleam"],
      project_id: Some("proj1"),
      estimated_minutes: Some(480),
      actual_minutes: 120,
    ),
    Task(
      id: "3",
      title: "Buy groceries",
      description: None,
      status: Todo,
      priority: Medium,
      created_at: DateTime(1640200000),
      due_date: Some(DateTime(1640400000)),
      recurrence: types.None,
      tags: ["personal"],
      project_id: None,
      estimated_minutes: Some(30),
      actual_minutes: 0,
    ),
  ]

  let sample_projects = [
    Project(
      id: "proj1",
      name: "Learning Project",
      description: Some("Learning new technologies"),
      color: "#3b82f6",
      created_at: DateTime(1639000000),
      archived: False,
    ),
  ]

  Model(
    tasks: sample_tasks,
    projects: sample_projects,
    new_task_title: "",
    selected_project: None,
    search_query: "",
    current_filter: All,
  )
}

// Update function
pub fn update(model: Model, msg: Msg) -> Model {
  case msg {
    UpdateNewTaskTitle(title) ->
      Model(..model, new_task_title: title)

    AddTask -> {
      case string.trim(model.new_task_title) {
        "" -> model
        title -> {
          let new_task = Task(
            id: "task_" <> string.inspect(list.length(model.tasks) + 1),
            title: title,
            description: None,
            status: Todo,
            priority: Medium,
            created_at: DateTime(1640300000), // In real app, use current time
            due_date: None,
            recurrence: types.None,
            tags: [],
            project_id: model.selected_project,
            estimated_minutes: None,
            actual_minutes: 0,
          )
          Model(
            ..model,
            tasks: [new_task, ..model.tasks],
            new_task_title: "",
          )
        }
      }
    }

    ToggleTaskComplete(task_id) -> {
      let updated_tasks = list.map(model.tasks, fn(task) {
        case task.id == task_id {
          True -> case task.status {
            Completed(_) -> Task(..task, status: Todo)
            _ -> helpers.complete_task(task, DateTime(1640400000))
          }
          False -> task
        }
      })
      Model(..model, tasks: updated_tasks)
    }

    DeleteTask(task_id) -> {
      let filtered_tasks = list.filter(model.tasks, fn(task) {
        task.id != task_id
      })
      Model(..model, tasks: filtered_tasks)
    }

    UpdateSearchQuery(query) ->
      Model(..model, search_query: query)

    SetFilter(filter) ->
      Model(..model, current_filter: filter)

    SelectProject(project_id) ->
      Model(..model, selected_project: project_id)
  }
}

// View helpers
fn priority_color(priority: Priority) -> String {
  case priority {
    Low -> "text-gray-500"
    Medium -> "text-blue-500"
    High -> "text-orange-500"
    Urgent -> "text-red-500"
  }
}

fn priority_text(priority: Priority) -> String {
  case priority {
    Low -> "Low"
    Medium -> "Med"
    High -> "High"
    Urgent -> "!!!"
  }
}

fn status_icon(status: TaskStatus) -> String {
  case status {
    Todo -> "○"
    InProgress -> "◐"
    Completed(_) -> "●"
    Cancelled(_) -> "✗"
  }
}

// Main view function
pub fn view(model: Model) -> Element(Msg) {
  let filtered_tasks = {
    let searched = case string.trim(model.search_query) {
      "" -> model.tasks
      query -> helpers.search_tasks(model.tasks, query)
    }

    let by_filter = case model.current_filter {
      All -> searched
      Active -> helpers.active_tasks(searched)
      CompletedFilter -> helpers.filter_by_status(searched, Completed(DateTime(0)))
    }

    helpers.sort_tasks(by_filter)
  }

  html.div([attribute.class("max-w-4xl mx-auto p-6 bg-white")], [
    html.h1([attribute.class("text-3xl font-bold text-gray-800 mb-6")], [
      element.text("Todo App")
    ]),

    // Add new task form
    html.div([attribute.class("mb-6 flex gap-2")], [
      html.input([
        attribute.type_("text"),
        attribute.placeholder("Add a new task..."),
        attribute.value(model.new_task_title),
        attribute.class("flex-1 px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"),
        event.on_input(UpdateNewTaskTitle),
      ]),
      html.button([
        attribute.class("px-6 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-500"),
        event.on_click(AddTask),
      ], [element.text("Add")]),
    ]),

    // Search and filters
    html.div([attribute.class("mb-4 flex gap-4 items-center")], [
      html.input([
        attribute.type_("text"),
        attribute.placeholder("Search tasks..."),
        attribute.value(model.search_query),
        attribute.class("px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"),
        event.on_input(UpdateSearchQuery),
      ]),

      html.div([attribute.class("flex gap-2")], [
        filter_button("All", All, model.current_filter),
        filter_button("Active", Active, model.current_filter),
        filter_button("Completed", CompletedFilter, model.current_filter),
      ]),
    ]),

    // Task list
    html.div([attribute.class("space-y-2")],
      list.map(filtered_tasks, fn(task) { task_view(task) })
    ),

    // Stats
    html.div([attribute.class("mt-8 p-4 bg-gray-50 rounded-lg")], [
      html.p([attribute.class("text-sm text-gray-600")], [
        element.text("Total tasks: " <> string.inspect(list.length(model.tasks))),
      ]),
      html.p([attribute.class("text-sm text-gray-600")], [
        element.text("Active: " <> string.inspect(list.length(helpers.active_tasks(model.tasks)))),
      ]),
    ]),
  ])
}

fn filter_button(label: String, filter: TaskFilter, current: TaskFilter) -> Element(Msg) {
  let is_active = filter == current
  let base_classes = "px-3 py-1 rounded-lg text-sm font-medium transition-colors"
  let classes = case is_active {
    True -> base_classes <> " bg-blue-500 text-white"
    False -> base_classes <> " bg-gray-200 text-gray-700 hover:bg-gray-300"
  }

  html.button([
    attribute.class(classes),
    event.on_click(SetFilter(filter)),
  ], [element.text(label)])
}

fn task_view(task: Task) -> Element(Msg) {
  html.div([
    attribute.class("flex items-center gap-3 p-3 border border-gray-200 rounded-lg hover:bg-gray-50")
  ], [
    // Completion toggle
    html.button([
      attribute.class("text-xl font-mono " <> case task.status {
        Completed(_) -> "text-green-500"
        _ -> "text-gray-400 hover:text-green-500"
      }),
      event.on_click(ToggleTaskComplete(task.id)),
    ], [element.text(status_icon(task.status))]),

    // Task content
    html.div([attribute.class("flex-1")], [
      html.div([attribute.class("flex items-center gap-2")], [
        html.span([
          attribute.class("font-medium " <> case task.status {
            Completed(_) -> "line-through text-gray-500"
            _ -> "text-gray-800"
          })
        ], [element.text(task.title)]),

        html.span([
          attribute.class("text-xs px-2 py-1 rounded " <> priority_color(task.priority) <> " bg-gray-100")
        ], [element.text(priority_text(task.priority))]),
      ]),

      case task.description {
        None -> element.none()
        Some(desc) -> html.p([
          attribute.class("text-sm text-gray-600 mt-1")
        ], [element.text(desc)])
      },
    ]),

    // Delete button
    html.button([
      attribute.class("text-red-500 hover:text-red-700 font-bold"),
      event.on_click(DeleteTask(task.id)),
    ], [element.text("×")]),
  ])
}

pub fn main() {
  let app = lustre.simple(init, update, view)
  let assert Ok(dispatch) = lustre.start(app, "#app", Nil)

  dispatch
}
