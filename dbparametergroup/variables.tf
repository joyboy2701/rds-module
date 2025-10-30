variable "instance_name" {
  description = "The name to use for all the instance resources"
  default     = "development2"
  #type        = string
}

variable "project" {
  description = "project"
  default     = "projectx"
  # type        = string
}

variable "environment" {
  description = "The name of environment"
  default     = "dev2"
  # type        = string
}

variable "description" {
  description = "The description of the DB parameter group"
  default     = ""
}

variable "name" {
  description = "The name of the DB parameter group"
  default     = ""
}
variable "family" {
  description = "The family of the DB parameter group"
}

variable "parameters" {
  description = "A list of DB parameter maps to apply"
  # type        = list(map(string))
  default = []
}


