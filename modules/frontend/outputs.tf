output "service_name" {
  value = kubernetes_service.frontend_service.metadata[0].name
}
