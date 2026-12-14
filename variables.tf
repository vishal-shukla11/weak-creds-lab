variable "aws_region" {
  description = "AWS region for the lab."
  type        = string
  default     = "ap-south-1"
}

variable "availability_zone" {
  description = "Availability zone for the Lightsail instance."
  type        = string
  default     = "ap-south-1a"
}

variable "instance_name" {
  description = "Lightsail instance name (kept generic so it does not hint at a lab)."
  type        = string
  default     = "meridian-intranet"
}

variable "blueprint_id" {
  description = "Lightsail Linux blueprint. Ubuntu 22.04."
  type        = string
  default     = "ubuntu_22_04"
}

variable "bundle_id" {
  description = "Lightsail bundle. large_3_1 = 8GB/2vCPU (~$44/mo) -- sized for 6 apps + 3 MySQL + Jenkins."
  type        = string
  default     = "large_3_1"
}

variable "allowed_cidr" {
  description = "CIDR allowed to reach HTTP (80) and SSH (22). 0.0.0.0/0 = open to the internet (operator-accepted for this lab)."
  type        = string
  default     = "0.0.0.0/0"
}
