output "resource_group" {
  value = azurerm_resource_group.moviematch.name
}

output "function_app_name" {
  value = azurerm_linux_function_app.api.name
}

output "function_app_url" {
  value = "https://${azurerm_linux_function_app.api.default_hostname}"
}

output "static_web_app_name" {
  value = azurerm_static_web_app.web.name
}

output "static_web_app_url" {
  value = "https://${azurerm_static_web_app.web.default_host_name}"
}