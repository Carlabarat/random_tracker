output "pubsub_topic_name" {
  value = google_pubsub_topic.tracker_positions.name
}

output "pubsub_topic_id" {
  value = google_pubsub_topic.tracker_positions.id
}

output "tracker_service_account" {
  value = google_service_account.tracker.email
}

output "terraform_state_bucket" {
  value = google_storage_bucket.terraform_state.name
}

output "next_steps" {
  value = <<-EOT
    1. Activa el backend GCS en main.tf
    2. Ejecuta: terraform init -migrate-state
    3. Exporta la clave: export GOOGLE_APPLICATION_CREDENTIALS="credentials/tracker-sa-key.json"
    4. Lanza: python pubsub_publisher.py --users 2
  EOT
}