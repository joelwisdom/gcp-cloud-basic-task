# Permissions

resource "google_service_account" "function_sa" {
  account_id   = "cloud-function-sa"
  display_name = "Cloud Function Service Account"
}

resource "google_project_iam_member" "function_sa_roles" {
  for_each = toset([
    "roles/storage.objectCreator",
    "roles/pubsub.subscriber",
    "roles/eventarc.eventReceiver",
  ])

  project = var.project_id
  role    = each.key
  member  = "serviceAccount:${google_service_account.function_sa.email}"
}
