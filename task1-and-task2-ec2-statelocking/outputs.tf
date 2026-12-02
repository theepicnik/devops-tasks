output "instance_ids" {
  value = merge(
    { for name, inst in aws_instance.five_instances : name => inst.id },
    { (var.protected_instance.name) = aws_instance.protected_instance.id }
  )
}

output "private_ips" {
  value = merge(
    { for name, inst in aws_instance.five_instances : name => inst.private_ip },
    { (var.protected_instance.name) = aws_instance.protected_instance.private_ip }
  )
}