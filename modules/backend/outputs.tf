output "service_name" {
  value = kubernetes_service.backend_service.metadata[0].name
}
