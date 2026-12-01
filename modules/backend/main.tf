resource "kubernetes_persistent_volume_claim" "sqlite_pvc" {
  metadata {
    name = "sqlite-pvc"
  }
  spec {
    access_modes = ["ReadWriteOnce"]
    resources {
      requests = {
        storage = "1Gi"
      }
    }
  }
}

resource "kubernetes_deployment" "backend_deployment" {
  metadata {
    name = "backend-deployment"
    labels = {
      app = "backend"
    }
  }
  spec {
    replicas = 2
    selector {
      match_labels = {
        app = "backend"
      }
    }
    template {
      metadata {
        labels = {
          app = "backend"
        }
      }
      spec {
        security_context {
          run_as_non_root = true
          run_as_user     = 1000
          fs_group        = 1000
        }
        container {
          name              = "backend"
          image             = "anfelmessai123/eventmanager-backend:latest"
          image_pull_policy = "Always"
          env {
            name  = "DATABASE_URL"
            value = "sqlite:////app/data/events.db"
          }
          port {
            container_port = 8000
          }
          resources {
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
          }
          liveness_probe {
            http_get {
              path = "/events/"
              port = 8000
            }
            initial_delay_seconds = 5
            period_seconds        = 10
          }
          readiness_probe {
            http_get {
              path = "/events/"
              port = 8000
            }
            initial_delay_seconds = 3
            period_seconds        = 5
          }
          volume_mount {
            name       = "sqlite-storage"
            mount_path = "/app/data"
          }
        }
        volume {
          name = "sqlite-storage"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim.sqlite_pvc.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "backend_service" {
  metadata {
    name = "backend-service"
  }
  spec {
    type = "ClusterIP"
    selector = {
      app = "backend"
    }
    port {
      port        = 8000
      target_port = 8000
    }
  }
}
