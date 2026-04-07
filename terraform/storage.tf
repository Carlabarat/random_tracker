resource "google_storage_bucket" "terraform_state" {
  name          = "risk-dp-terraform-state-${var.project_id}"
  location      = var.region
  force_destroy = false

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      num_newer_versions = 5
      with_state         = "ARCHIVED"
    }
    action {
      type = "Delete"
    }
  }

  labels = {
    env     = var.environment
    project = "risk-dp"
  }
}