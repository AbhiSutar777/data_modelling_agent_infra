
# -------------------------------------------------------------------
# Compute Engine VM
# Purpose: Deploy the Data Modelling Agent application on a GCP VM.
# -------------------------------------------------------------------

resource "google_compute_instance" "app_vm" {

  # Basic VM configuration
  project      = var.project_id
  name         = var.vm_name
  machine_type = var.machine_type
  zone         = var.zone

  # -----------------------------------------------------------------
  # Boot Disk Configuration
  # Uses Ubuntu 24.04 LTS as the operating system.
  # -----------------------------------------------------------------
  boot_disk {
    initialize_params {
      image = "projects/ubuntu-os-cloud/global/images/family/ubuntu-2404-lts-amd64"
      size  = 20
      type  = "pd-balanced"
    }
  }

  # -----------------------------------------------------------------
  # Network Configuration
  # Connects the VM to the existing VPC and subnet.
  # External IP is currently enabled for package installation
  # and outbound internet connectivity.
  # -----------------------------------------------------------------
  network_interface {
    network    = var.network
    subnetwork = var.subnetwork

    access_config {}
  }

  # -----------------------------------------------------------------
  # Service Account Configuration
  # Uses the existing VM service account instead of the default
  # Compute Engine service account.
  #
  # The service account requires:
  # - Artifact Registry Reader
  # - Secret Manager Secret Accessor
  # - Logging Writer
  # - Monitoring Metric Writer
  # -----------------------------------------------------------------
  service_account {
    email = var.service_account_email

    scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }

  # Network tags used by VPC firewall rules.
  tags = [
    "app-server",
    "iap-ssh"
  ]

  # -----------------------------------------------------------------
  # VM Startup Script
  #
  # Executes automatically during VM startup.
  # Installs required dependencies, authenticates with GCP services,
  # retrieves the application secret and deploys the Docker container.
  #
  # Using metadata instead of metadata_startup_script allows the
  # startup script metadata to be updated without forcing VM
  # replacement.
  # -----------------------------------------------------------------
  metadata = {
    "startup-script" = <<-EOT
      #!/bin/bash

      # Stop execution if any command fails.
      set -e

      # Set root environment because the startup script executes
      # with root privileges.
      export HOME=/root
      export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

      echo "Starting Data Modelling Agent deployment..."

      # =============================================================
      # STEP 1: Clean Existing Google Cloud Repository Configuration
      # =============================================================

      # Remove the previously registered Google Cloud CLI repository.
      # This prevents APT from using an outdated signing key before
      # we configure the repository correctly.
      rm -f /etc/apt/sources.list.d/google-cloud-sdk.list

      # Remove previously configured Google Cloud signing keys.
      rm -f /etc/apt/keyrings/cloud.google.gpg
      rm -f /usr/share/keyrings/cloud.google.gpg

      # =============================================================
      # STEP 2: Install Docker and Required Linux Packages
      # =============================================================

      # Refresh Ubuntu package repository information.
      apt-get update -y

      # Install Docker Engine and utilities required for installation.
      apt-get install -y \
        ca-certificates \
        curl \
        gnupg \
        docker.io

      # =============================================================
      # STEP 3: Install Google Cloud CLI
      # =============================================================

      # Create directory for trusted repository signing keys.
      install -d -m 0755 /usr/share/keyrings

      # Download and convert the official Google Cloud package
      # signing key into the binary keyring format expected by APT.
      curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg \
        | gpg --dearmor --yes \
        -o /usr/share/keyrings/cloud.google.gpg

      # Allow APT to read the signing key.
      chmod 644 /usr/share/keyrings/cloud.google.gpg

      # Register the official Google Cloud CLI package repository.
      echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" \
        > /etc/apt/sources.list.d/google-cloud-sdk.list

      # Refresh package information with the correctly configured key.
      apt-get update -y

      # Install Google Cloud CLI.
      apt-get install -y google-cloud-cli

      # =============================================================
      # STEP 4: Start Docker Service
      # =============================================================

      # Enable Docker to start automatically after VM reboots.
      systemctl enable docker

      # Start Docker immediately.
      systemctl start docker

      # Create Docker configuration directory for root.
      install -d -m 0700 /root/.docker

      # =============================================================
      # STEP 5: Authenticate with Artifact Registry
      # =============================================================

      # Configure Docker to use Google Cloud CLI credentials
      # when communicating with Artifact Registry.
      #
      # Authentication uses the VM's attached service account.
      gcloud auth configure-docker ${var.artifact_registry_hostname} --quiet

      # Display the active Google Cloud identity for verification.
      gcloud auth list --filter=status:ACTIVE --format="value(account)"

      # =============================================================
      # STEP 6: Pull Application Docker Image
      # =============================================================

      # Download the application image from Artifact Registry.
      docker pull ${var.container_image}

      # =============================================================
      # STEP 7: Retrieve Gemini API Key from Secret Manager
      # =============================================================

      # Initialize the API key variable.
      GEMINI_API_KEY=""

      # Retry secret retrieval to handle temporary IAM propagation
      # or service availability issues.
      for attempt in {1..10}; do

        if GEMINI_API_KEY=$(gcloud secrets versions access latest \
            --secret=gemini-api-key \
            --project=${var.project_id} 2>/dev/null); then
          break
        fi

        echo "Waiting for Secret Manager access... attempt $attempt"

        # Wait 10 seconds before retrying.
        sleep 10

      done

      # Stop deployment if the secret could not be retrieved.
      if [ -z "$GEMINI_API_KEY" ]; then
        echo "ERROR: Unable to retrieve Gemini API key"
        exit 1
      fi

      # =============================================================
      # STEP 8: Deploy Application Container
      # =============================================================

      # Export API key so Docker can pass it to the application.
      export GEMINI_API_KEY

      # Remove any existing container with the same name.
      # Ignore errors if the container does not exist.
      docker rm -f data-modelling-agent || true

      # Start the Data Modelling Agent application.
      docker run -d \
        --name data-modelling-agent \
        --restart unless-stopped \
        -p ${var.app_port}:${var.app_port} \
        -e GEMINI_API_KEY \
        ${var.container_image}

      # Remove API key from the startup script environment.
      unset GEMINI_API_KEY

      echo "Data Modelling Agent deployment completed successfully."

    EOT
  }

  # -----------------------------------------------------------------
  # VM Lifecycle Configuration
  # -----------------------------------------------------------------

  # Allows Terraform to stop the VM when an update requires it.
  allow_stopping_for_update = true

  # Allows Terraform to delete the VM when explicitly requested.
  deletion_protection = false

  # VM restart and maintenance behaviour.
  scheduling {
    automatic_restart   = true
    on_host_maintenance = "MIGRATE"
  }

  # Resource labels for identification, filtering and cost tracking.
  labels = {
    environment = var.environment
    application = "data-modelling-agent"
    managed_by  = "terraform"
  }
}


###---------------------------------------------------------------------
### Login to vm... 
# gcloud compute ssh dev-data-agent-vm `  --zone=asia-south1-a `  --project=data-agent-dev-519414 `  --tunnel-through-iap
# gcloud compute ssh prod-data-agent-vm `  --zone=asia-south1-a `  --project=data-agent-prod-519414 `  --tunnel-through-iap

### Check the startup-script status...
# sudo systemctl status google-startup-scripts.service --no-pager

### Check startupscript log...
# sudo journalctl -u google-startup-scripts.service -b -n 15 --no-pager

### Check docker image status
# sudo docker ps -a