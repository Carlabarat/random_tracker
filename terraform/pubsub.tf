resource "google_pubsub_topic" "tracker_positions" {
  name = "tracker-positions"

  message_retention_duration = "604800s"

  labels = {
    env     = var.environment
    project = "risk-dp"
  }
}

resource "google_pubsub_subscription" "dataflow_sub" {
  name  = "tracker-positions-dataflow-sub"
  topic = google_pubsub_topic.tracker_positions.name

  ack_deadline_seconds = 60

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dead_letter.id
    max_delivery_attempts = 5
  }

  labels = {
    env     = var.environment
    project = "risk-dp"
  }
}

resource "google_pubsub_topic" "dead_letter" {
  name = "tracker-positions-dead-letter"

  labels = {
    env     = var.environment
    project = "risk-dp"
  }
}

resource "google_pubsub_subscription" "debug_sub" {
  name  = "tracker-positions-debug-sub"
  topic = google_pubsub_topic.tracker_positions.name

  expiration_policy {
    ttl = "604800s"
  }

  labels = {
    env     = var.environment
    project = "risk-dp"
  }
}