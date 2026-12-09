resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

resource "azurerm_resource_group" "moviematch" {
  name     = "rg-moviematch-dev"
  location = "France Central"
}

# Service 1 : interface React, servie par le site web statique d'un compte de stockage
resource "azurerm_storage_account" "web" {
  name                     = "stmmweb${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.moviematch.name
  location                 = azurerm_resource_group.moviematch.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_account_static_website" "web" {
  storage_account_id = azurerm_storage_account.web.id
  index_document     = "index.html"
  error_404_document = "index.html"
}

# Service 2 : API de recommandation (FastAPI sur Azure Functions, plan Flex Consumption)
resource "azurerm_storage_account" "func" {
  name                     = "stmm${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.moviematch.name
  location                 = azurerm_resource_group.moviematch.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "deploy" {
  name                  = "app-package"
  storage_account_id    = azurerm_storage_account.func.id
  container_access_type = "private"
}

resource "azurerm_service_plan" "func" {
  name                = "asp-moviematch-flex"
  resource_group_name = azurerm_resource_group.moviematch.name
  location            = azurerm_resource_group.moviematch.location
  os_type             = "Linux"
  sku_name            = "FC1"
}

resource "azurerm_function_app_flex_consumption" "api" {
  name                = "func-moviematch-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.moviematch.name
  location            = azurerm_resource_group.moviematch.location
  service_plan_id     = azurerm_service_plan.func.id

  storage_container_type      = "blobContainer"
  storage_container_endpoint  = "${azurerm_storage_account.func.primary_blob_endpoint}${azurerm_storage_container.deploy.name}"
  storage_authentication_type = "StorageAccountConnectionString"
  storage_access_key          = azurerm_storage_account.func.primary_access_key

  runtime_name           = "python"
  runtime_version        = "3.11"
  maximum_instance_count = 40
  instance_memory_in_mb  = 2048

  site_config {}

  app_settings = {
    ALLOWED_ORIGINS = trimsuffix(azurerm_storage_account.web.primary_web_endpoint, "/")
  }
}
