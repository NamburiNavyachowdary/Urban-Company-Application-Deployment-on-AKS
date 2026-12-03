# Create Resource Group

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}


# Network Module

module "network" {
  source = "./modules/network"

  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  vnet_name           = var.vnet_name
}


# Virtual Machine Module

module "vm" {
  source = "./modules/vm"

  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  vm_name         = var.vm_name
  vm_size         = var.vm_size
  admin_username  = var.admin_username
  admin_public_ip = var.admin_public_ip

  ssh_public_key = file(var.ssh_public_key_path)

  subnet_id = module.network.vm_subnet_id
}


# Azure Container Registry Module

module "acr" {
  source = "./modules/acr"

  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  acr_name = var.acr_name
}


# Azure Kubernetes Service Module

module "aks" {
  source              = "./modules/aks"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  aks_name            = var.aks_name
  node_count          = var.aks_node_count
  vm_size             = var.aks_vm_size
  subnet_id           = module.network.aks_subnet_id
}


# VM Permission to Push Images into ACR

resource "azurerm_role_assignment" "vm_acr_push" {
  scope                = module.acr.acr_id
  role_definition_name = "AcrPush"
  principal_id         = module.vm.principal_id

  skip_service_principal_aad_check = true
}


# VM Permission to Read ACR Resource Details

resource "azurerm_role_assignment" "vm_acr_reader" {
  scope                = module.acr.acr_id
  role_definition_name = "Reader"
  principal_id         = module.vm.principal_id

  skip_service_principal_aad_check = true
}


# AKS Permission to Pull Images from ACR

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = module.acr.acr_id
  role_definition_name = "AcrPull"
  principal_id         = module.aks.kubelet_identity_id

  skip_service_principal_aad_check = true
}


# Permission to Retrieve AKS Credentials

resource "azurerm_role_assignment" "aks_cluster_user" {
  scope                = module.aks.aks_id
  role_definition_name = "Azure Kubernetes Service Cluster User Role"
  principal_id         = var.aks_admin_object_id
}


# Permission to Manage Kubernetes Resources

resource "azurerm_role_assignment" "aks_cluster_admin" {
  scope                = module.aks.aks_id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = var.aks_admin_object_id
}