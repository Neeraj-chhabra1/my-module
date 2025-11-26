variable "instance" { 
    description = "instance type"
    validation {
      condition = startswith(var.instance, "t3.micro")
      error_message = "instance is not the right type"
    }
  
}