# 1. Pub/Sub Topic (The trigger)
resource "google_pubsub_topic" "input_topic" {
  name = "eda-input-topic"
}

# 2. Storage Bucket (The destination)
resource "google_storage_bucket" "data_bucket" {
  name          = var.bucket_name
  location      = var.region
  force_destroy = true

  uniform_bucket_level_access = true
}

# 3. Source Code Management
resource "google_storage_bucket" "source_bucket" {
  name     = "${var.project_id}-function-source"
  location = var.region
}

data "archive_file" "source_zip" {
  type        = "zip"
  source_dir  = "${path.module}/function_source"
  output_path = "${path.module}/function.zip"
}

resource "google_storage_bucket_object" "source_code" {
  name   = "source-${data.archive_file.source_zip.output_md5}.zip"
  bucket = google_storage_bucket.source_bucket.name
  source = data.archive_file.source_zip.output_path
}

# 4. Cloud Function (2nd Gen)
resource "google_cloudfunctions2_function" "eda_function" {
  name     = "eda-message-processor"
  location = var.region

  build_config {
    runtime     = "python310"
    entry_point = "process_pubsub_message"
    source {
      storage_source {
        bucket = google_storage_bucket.source_bucket.name
        object = google_storage_bucket_object.source_code.name
      }
    }
  }

  service_config {
    service_account_email = google_service_account.function_sa.email
    environment_variables = {
      GCS_BUCKET = google_storage_bucket.data_bucket.name
    }
  }

  event_trigger {
    trigger_region = var.region
    event_type     = "google.cloud.pubsub.topic.v1.messagePublished"
    pubsub_topic   = google_pubsub_topic.input_topic.id
    retry_policy   = "RETRY_POLICY_RETRY"
  }
}
