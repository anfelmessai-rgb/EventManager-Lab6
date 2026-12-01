resource "kubernetes_deployment" "frontend_deployment" {
  metadata {
    name = "frontend-deployment"
    labels = {
      app = "frontend"
    }
  }
  spec {
    replicas = 2
    selector {
      match_labels = {
        app = "frontend"
      }
    }
    template {
      metadata {
        labels = {
          app = "frontend"
        }
      }
      spec {
        security_context {
          run_as_non_root = true
          run_as_user     = 1000
        }
        container {
          name  = "frontend"
          image = "anfelmessai123/eventmanager-frontend:latest"
          port {
            container_port = 80
          }
          env {
            name  = "VITE_API_BASE_URL"
            value = "http://192.168.1.6:8000"
          }
          resources {
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "frontend_service" {
  wait_for_load_balancer = false
  metadata {
    name = "frontend-service"
  }
  spec {
    type = "LoadBalancer"
    selector = {
      app = "frontend"
    }
    port {
      port        = 80
      target_port = 80
    }
  }
}
