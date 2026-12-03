output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "vm_name" {
  value = module.vm.vm_name
}

output "vm_public_ip" {
  value = module.vm.public_ip
}

output "vm_private_ip" {
  value = module.vm.private_ip
}

output "acr_name" {
  value = module.acr.acr_name
}

output "acr_login_server" {
  value = module.acr.login_server
}

output "aks_name" {
  value = module.aks.aks_name
}

output "aks_node_resource_group" {
  value = module.aks.node_resource_group
}

output "ssh_command" {
  value = "ssh ${var.admin_username}@${module.vm.public_ip}"
}

output "aks_connection_command" {
  value = "az aks get-credentials --resource-group ${azurerm_resource_group.rg.name} --name ${module.aks.aks_name}"
}