variable "instances" {
  description = "Map of EC2 instances to create"
  type = map(object({
    ami           = string
    instance_type = string
    key_name      = string
    volume_type   = string
    volume_size   = number
    iops          = optional(number)
    environment   = string
    owner         = string
  }))
}

variable "protected_instance" {
  description = "One critical EC2 instance protected from accidental deletion"
  type = object({
    name          = string
    ami           = string
    instance_type = string
    key_name      = string
    volume_type   = string
    volume_size   = number
    iops          = optional(number)
    environment   = string
    owner         = string
  })
}