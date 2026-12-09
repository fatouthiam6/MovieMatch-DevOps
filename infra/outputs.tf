output "resource_group" {
  value = azurerm_resource_group.moviematch.name
}

output "function_app_name" {
  value = azurerm_function_app_flex_consumption.api.name
}

output "function_app_url" {
  value = "https://${azurerm_function_app_flex_consumption.api.default_hostname}"
}

output "web_storage_name" {
  value = azurerm_storage_account.web.name
}

output "web_url" {
  value = trimsuffix(azurerm_storage_account.web.primary_web_endpoint, "/")
}
