resource "aws_instance" "five_instances" {
  for_each = var.instances

  ami           = each.value.ami
  instance_type = each.value.instance_type
  key_name      = each.value.key_name

  root_block_device {
    volume_type = each.value.volume_type
    volume_size = each.value.volume_size
    iops        = contains(["io1", "io2"], each.value.volume_type) ? each.value.iops : null
  }

  tags = {
    Name        = each.key
    Environment = each.value.environment
    Owner       = each.value.owner
  }
}

resource "aws_instance" "protected_instance" {
  ami           = var.protected_instance.ami
  instance_type = var.protected_instance.instance_type
  key_name      = var.protected_instance.key_name

  root_block_device {
    volume_type = var.protected_instance.volume_type
    volume_size = var.protected_instance.volume_size
    iops        = contains(["io1", "io2"], var.protected_instance.volume_type) ? var.protected_instance.iops : null
  }

  tags = {
    Name        = var.protected_instance.name
    Environment = var.protected_instance.environment
    Owner       = var.protected_instance.owner
  }

  lifecycle {
    prevent_destroy = true
  }
}