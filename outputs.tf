# Resource IDs and API URLs

output "pubsub_topic_id" {
  value = google_pubsub_topic.input_topic.id
}

output "function_uri" {
  value       = google_cloudfunctions2_function.eda_function.service_config[0].uri
  description = "The URL of the underlying Cloud Run service"
}

output "storage_bucket_name" {
  value = google_storage_bucket.data_bucket.name
}