terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "labreserve" {
  name     = "labreserve-rg"
  location = "Southeast Asia"

  tags = {
    project     = "Labreserve"
    environment = "development"
  }
}
