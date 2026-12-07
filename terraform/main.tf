# Resource Group
resource "azurerm_resource_group" "labreserve" {
  name     = "labreserve-rg"
  location = var.location

  tags = {
    project     = var.project_name
    environment = "development"
    managed_by  = "terraform"
  }
}

# Virtual Network
resource "azurerm_virtual_network" "labreserve" {
  name                = "labreserve-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.labreserve.name
}

# Subnet
resource "azurerm_subnet" "labreserve" {
  name                 = "labreserve-subnet"
  resource_group_name  = azurerm_resource_group.labreserve.name
  virtual_network_name = azurerm_virtual_network.labreserve.name
  address_prefixes     = ["10.0.1.0/24"]
}

# Network Security Group
resource "azurerm_network_security_group" "labreserve" {
  name                = "labreserve-nsg"
  location            = var.location
  resource_group_name = azurerm_resource_group.labreserve.name

  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_allowed_ip
    destination_address_prefix = "*"
  }
}

# Associate NSG with Subnet
resource "azurerm_subnet_network_security_group_association" "labreserve" {
  subnet_id                 = azurerm_subnet.labreserve.id
  network_security_group_id = azurerm_network_security_group.labreserve.id
}

# Public IP
resource "azurerm_public_ip" "labreserve" {
  name                = "labreserve-public-ip"
  location            = var.location
  resource_group_name = azurerm_resource_group.labreserve.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# Network Interface
resource "azurerm_network_interface" "labreserve" {
  name                = "labreserve-nic"
  location            = var.location
  resource_group_name = azurerm_resource_group.labreserve.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.labreserve.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.labreserve.id
  }
}

# Ubuntu Virtual Machine
resource "azurerm_linux_virtual_machine" "labreserve" {
  name                = "labreserve-vm"
  resource_group_name = azurerm_resource_group.labreserve.name
  location            = var.location
  size                = var.vm_size
  zone                = "1"

  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.labreserve.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = {
    project     = var.project_name
    environment = "development"
    managed_by  = "terraform"
  }
}
