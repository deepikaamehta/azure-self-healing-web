output "site_url" {
  value = "http://${azurerm_public_ip.web.ip_address}"
}

output "break_it" {
  description = "Stops the web server so you can watch it heal."
  value       = "az vm run-command invoke -g ${azurerm_resource_group.main.name} -n ${azurerm_linux_virtual_machine.web.name} --command-id RunShellScript --scripts 'systemctl stop nginx'"
}
