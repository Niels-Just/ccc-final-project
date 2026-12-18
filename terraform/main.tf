# §6.2 – The Three Data App as code. Everything is named "tf-" so it lives
# next to the manual setup, and `terraform destroy` only removes this copy.

# ---------- VPC network, subnet, connector ----------

resource "google_compute_network" "vpc" {
  name                    = "tf-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "connector" {
  name          = "tf-subnet-connector"
  network       = google_compute_network.vpc.id
  region        = var.region
  ip_cidr_range = "10.30.0.0/28"

  private_ip_google_access = true # lets VPC traffic reach Google APIs and *.run.app without a public IP

  log_config { # VPC flow logs
    aggregation_interval = "INTERVAL_10_MIN"
  }
}

# Explicit deny-all ingress instead of relying on the implied default.
# Google adds its own higher-priority rules for the connector.
resource "google_compute_firewall" "deny_all_ingress" {
  name          = "tf-deny-all-ingress"
  network       = google_compute_network.vpc.id
  direction     = "INGRESS"
  priority      = 65534
  source_ranges = ["0.0.0.0/0"]
  deny {
    protocol = "all"
  }
}

resource "google_vpc_access_connector" "connector" {
  name          = "tf-connector"
  region        = var.region
  min_instances = 2
  max_instances = 3
  subnet {
    name = google_compute_subnetwork.connector.name
  }
}

# ---------- Cloud SQL MySQL, private IP only ----------

# A private IP needs a reserved range that Google's service network peers into.
resource "google_compute_global_address" "db_range" {
  name          = "tf-db-range"
  network       = google_compute_network.vpc.id
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
}

resource "google_service_networking_connection" "db" {
  network                 = google_compute_network.vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.db_range.name]
  deletion_policy         = "ABANDON" # lets `terraform destroy` finish; removed with the VPC
}

resource "google_sql_database_instance" "db" {
  name                = "tf-ccc-db"
  region              = var.region
  database_version    = "MYSQL_8_4"
  deletion_protection = false
  depends_on          = [google_service_networking_connection.db]

  settings {
    edition = "ENTERPRISE"
    tier    = "db-custom-1-3840"
    ip_configuration {
      ipv4_enabled    = false # no public IP
      private_network = google_compute_network.vpc.id
      ssl_mode        = "TRUSTED_CLIENT_CERTIFICATE_REQUIRED" # the Cloud SQL connector presents a short-lived client cert
    }
    backup_configuration {
      enabled            = true
      binary_log_enabled = true # point-in-time recovery for MySQL
    }
    database_flags {
      name  = "cloudsql_iam_authentication"
      value = "on"
    }
    database_flags {
      name  = "skip_show_database" # CKV_GCP_138: users only see databases they have privileges on
      value = "on"
    }
  }
}

resource "google_sql_database" "quiz" {
  name     = "quiz"
  instance = google_sql_database_instance.db.name
}

# Same login as the manual setup: the backend runs as the default compute
# service account and signs in to MySQL with IAM, so there is no password.
resource "google_sql_user" "backend" {
  name     = "${data.google_project.this.number}-compute@developer.gserviceaccount.com"
  instance = google_sql_database_instance.db.name
  type     = "CLOUD_IAM_SERVICE_ACCOUNT"
}

data "google_project" "this" {}

# ---------- Cloud Run ----------

resource "google_cloud_run_v2_service" "backend" {
  name                = "tf-backend"
  location            = var.region
  ingress             = "INGRESS_TRAFFIC_INTERNAL_ONLY"
  deletion_protection = false

  template {
    vpc_access {
      connector = google_vpc_access_connector.connector.id
      egress    = "PRIVATE_RANGES_ONLY"
    }
    containers {
      image = "europe-west1-docker.pkg.dev/${var.project_id}/three-data/backend:latest"
      env {
        name  = "INSTANCE_CONNECTION_NAME"
        value = google_sql_database_instance.db.connection_name
      }
      env {
        name  = "DB_IAM_USER"
        value = trimsuffix(google_sql_user.backend.name, ".gserviceaccount.com") # MySQL login name drops the domain
      }
      env {
        name  = "DB_NAME"
        value = google_sql_database.quiz.name
      }
      env {
        name  = "PRIVATE_IP"
        value = "true"
      }
    }
  }
}

resource "google_cloud_run_v2_service" "frontend" {
  name                = "tf-frontend"
  location            = var.region
  deletion_protection = false

  template {
    vpc_access {
      connector = google_vpc_access_connector.connector.id
      egress    = "ALL_TRAFFIC" # backend calls go through the VPC, so internal ingress accepts them
    }
    containers {
      image = "europe-west1-docker.pkg.dev/${var.project_id}/cloud-run-source-deploy/frontend:latest"
      env {
        name  = "API_ADDRESS"
        value = google_cloud_run_v2_service.backend.uri
      }
    }
  }
}

# Open both to unauthenticated calls; the backend is still only reachable from the VPC (internal ingress).
resource "google_cloud_run_v2_service_iam_member" "public" {
  for_each = toset([google_cloud_run_v2_service.backend.name, google_cloud_run_v2_service.frontend.name])
  name     = each.value
  location = var.region
  role     = "roles/run.invoker"
  member   = "allUsers"
}

output "frontend_url" {
  value = google_cloud_run_v2_service.frontend.uri
}
