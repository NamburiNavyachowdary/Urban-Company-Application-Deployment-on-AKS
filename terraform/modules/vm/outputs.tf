output "vm_id" {
  value = azurerm_linux_virtual_machine.vm.id
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.vm.name
}

output "public_ip" {
  value = azurerm_public_ip.vm_ip.ip_address
}

output "private_ip" {
  value = azurerm_network_interface.vm_nic.private_ip_address
}

output "principal_id" {
  value = azurerm_linux_virtual_machine.vm.identity[0].principal_id
}