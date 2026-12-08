resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

resource "azurerm_resource_group" "moviematch" {
  name     = "rg-moviematch-dev"
  location = "France Central"
}

# Service 1 : interface React
resource "azurerm_static_web_app" "web" {
  name                = "swa-moviematch-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.moviematch.name
  location            = "westeurope"
  sku_tier            = "Free"
  sku_size            = "Free"
}

# Service 2 : API de recommandation (FastAPI sur Azure Functions)
resource "azurerm_storage_account" "func" {
  name                     = "stmm${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.moviematch.name
  location                 = azurerm_resource_group.moviematch.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_service_plan" "func" {
  name                = "asp-moviematch"
  resource_group_name = azurerm_resource_group.moviematch.name
  location            = azurerm_resource_group.moviematch.location
  os_type             = "Linux"
  sku_name            = "Y1"
}

resource "azurerm_linux_function_app" "api" {
  name                       = "func-moviematch-${random_string.suffix.result}"
  resource_group_name        = azurerm_resource_group.moviematch.name
  location                   = azurerm_resource_group.moviematch.location
  service_plan_id            = azurerm_service_plan.func.id
  storage_account_name       = azurerm_storage_account.func.name
  storage_account_access_key = azurerm_storage_account.func.primary_access_key
  https_only                 = true

  site_config {
    application_stack {
      python_version = "3.12"
    }
  }

  app_settings = {
    FUNCTIONS_WORKER_RUNTIME = "python"
    ALLOWED_ORIGINS          = "https://${azurerm_static_web_app.web.default_host_name}"
  }
}