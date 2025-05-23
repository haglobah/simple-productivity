import gleam/option.{type Option}

// First, let's model time-related concepts
pub type DateTime {
  DateTime(timestamp: Int)  // Unix timestamp for simplicity
}

// Priority levels - using custom types (ADTs)
pub type Priority {
  Low
  Medium
  High
  Urgent
}

// Task status - notice how we make impossible states impossible
pub type TaskStatus {
  Todo
  InProgress
  Completed(completed_at: DateTime)
  Cancelled(reason: String)
}

// Recurrence patterns
pub type RecurrencePattern {
  None
  Daily
  Weekly
  Monthly
  Custom(days: Int)
}

// Core Task type
pub type Task {
  Task(
    id: String,
    title: String,
    description: Option(String),
    status: TaskStatus,
    priority: Priority,
    created_at: DateTime,
    due_date: Option(DateTime),
    recurrence: RecurrencePattern,
    tags: List(String),
    project_id: Option(String),
    // Estimated time in minutes
    estimated_minutes: Option(Int),
    // Actual time spent in minutes
    actual_minutes: Int,
  )
}

// Projects to organize tasks
pub type Project {
  Project(
    id: String,
    name: String,
    description: Option(String),
    color: String, // hex color
    created_at: DateTime,
    archived: Bool,
  )
}

// Time tracking entries
pub type TimeEntry {
  TimeEntry(
    id: String,
    task_id: String,
    started_at: DateTime,
    ended_at: Option(DateTime), // None means currently running
    description: Option(String),
  )
}
