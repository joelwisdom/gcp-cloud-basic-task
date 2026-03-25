# GCP Event-Driven Architecture (EDA) Task

This project demonstrates a basic Event-Driven Architecture on Google Cloud Platform using Terraform. It sets up a pipeline where a message published to a Pub/Sub topic triggers a Cloud Function, which then processes the message and stores the content as a text file in a Cloud Storage bucket.

## Architecture Overview

1.  **Pub/Sub Topic**: Acts as the entry point for events.
2.  **Cloud Function (2nd Gen)**: A Python-based function triggered by the Pub/Sub topic via Eventarc.
3.  **Cloud Storage (GCS)**: 
    *   A source bucket to store the function's deployment code.
    *   A data bucket to store the processed output files.
4.  **IAM**: A dedicated service account with least-privilege permissions (`Storage Object Creator`, `Pub/Sub Subscriber`, `Eventarc Event Receiver`).

## Project Structure

```text
.
├── main.tf            # Core resources: Pub/Sub, GCS, and Cloud Function
├── iam.tf             # Service accounts and IAM role bindings
├── provider.tf        # Terraform and GCP provider configuration
├── variables.tf       # Input variable definitions
├── outputs.tf         # Useful resource IDs and URLs
├── terraform.tfvars   # Environment-specific values (not committed)
└── function_source/   # Python application logic
    ├── main.py
    └── requirements.txt
```

## Prerequisites

-   Terraform (>= 1.0.0)
-   Google Cloud SDK (gcloud)
-   An active GCP Project with billing enabled.

## Deployment

1.  **Authenticate with GCP**:
    ```bash
    gcloud auth application-default login
    ```

2.  **Configure Variables**:
    Create a `terraform.tfvars` file (this is ignored by git) and provide your project details:
    ```hcl
    project_id  = "your-gcp-project-id"
    region      = "us-east1"
    bucket_name = "your-unique-data-bucket-name"
    ```

3.  **Initialize and Apply**:
    ```bash
    terraform init
    terraform apply
    ```

## Testing the Workflow

Once deployed, you can trigger the architecture by publishing a message to the Pub/Sub topic:

```bash
gcloud pubsub topics publish eda-input-topic --message="Hello from the CLI!"
```

Check the destination bucket to see the generated file:
```bash
# Replace with your actual bucket name
gsutil ls gs://your-unique-data-bucket-name/
```

### Triggering via REST API
 Alternatively, you can trigger the flow by sending a POST request to the Google Pub/Sub API. Ensure you replace YOUR_PROJECT_ID with your actual project ID: 
 ```bash
curl -X POST \
-H "Authorization: Bearer $(gcloud auth print-access-token)" \
-H "Content-Type: application/json" \
-d '{"messages": [{"data": "SGVsbG8gV29ybGQ="}]}' \
"https://pubsub.googleapis.com/v1/projects/YOUR_PROJECT_ID/topics/YOUR_TOPIC_NAME:publish"
```

## Cleanup

To avoid ongoing charges, destroy the resources when finished:

```bash
terraform destroy
```

---
*Created by jwisdom*