resource "google_service_account" "tracker" {
  account_id   = "risk-tracker"
  display_name = "Risk DP — Tracker (local publisher)"
  description  = "Usado por pubsub_publisher.py para publicar en Pub/Sub"
}

resource "google_pubsub_topic_iam_member" "tracker_publisher" {
  topic  = google_pubsub_topic.tracker_positions.name
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:${google_service_account.tracker.email}"
}

resource "google_service_account_key" "tracker_key" {
  service_account_id = google_service_account.tracker.name
}

resource "local_sensitive_file" "tracker_key_file" {
  content  = base64decode(google_service_account_key.tracker_key.private_key)
  filename = "${path.module}/../credentials/tracker-sa-key.json"
}