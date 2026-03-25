import functions_framework
from google.cloud import storage
import base64
import datetime
import os

@functions_framework.cloud_event
def process_pubsub_message(cloud_event):
    # 1. Extract the message from Pub/Sub (it arrives Base64 encoded)
    pubsub_message = base64.b64decode(cloud_event.data["message"]["data"]).decode()
    
    # 2. Connect to GCS using environment variables
    storage_client = storage.Client()
    bucket_name = os.environ.get("GCS_BUCKET")
    bucket = storage_client.bucket(bucket_name)
    
    # 3. Create a unique filename
    filename = f"message_{datetime.datetime.now().isoformat()}.txt"
    blob = bucket.blob(filename)
    
    # 4. Upload the message content as a file
    blob.upload_from_string(pubsub_message)
    print(f"File {filename} uploaded successfully.")