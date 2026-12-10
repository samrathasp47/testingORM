terraform {
  required_version = ">= 1.0.0"

  required_providers {
    oci = {
      source = "oracle/oci"
    }
  }
}

# Resource Manager supplies authentication.
provider "oci" {
  region = var.region
}

variable "region" {
  type        = string
  description = "OCI region, for example us-ashburn-1"
}

variable "compartment_ocid" {
  type        = string
  description = "Compartment where the instance will be created"
}

variable "availability_domain" {
  type        = string
  description = "Full availability domain name, including its prefix"
}

variable "subnet_ocid" {
  type        = string
  description = "OCID of an existing subnet"
}

variable "image_ocid" {
  type        = string
  description = "Regional Oracle Linux x86 image compatible with E4 Flex"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key text, not a private key or file path"
}

variable "instance_name" {
  type    = string
  default = "orm-demo-instance"
}

variable "assign_public_ip" {
  type        = bool
  description = "Enable only when using a subnet that permits public IPs"
  default     = false
}

resource "oci_core_instance" "demo" {
  compartment_id      = var.compartment_ocid
  availability_domain = var.availability_domain
  display_name        = var.instance_name
  shape               = "VM.Standard.E4.Flex"

  shape_config {
    ocpus         = 1
    memory_in_gbs = 8
  }

  create_vnic_details {
    subnet_id        = var.subnet_ocid
    assign_public_ip = var.assign_public_ip
  }

  source_details {
    source_type = "image"
    source_id   = var.image_ocid
  }

  metadata = {
    ssh_authorized_keys = trimspace(var.ssh_public_key)
  }
}

output "instance_ocid" {
  value = oci_core_instance.demo.id
}

output "private_ip" {
  value = oci_core_instance.demo.private_ip
}

output "public_ip" {
  value = oci_core_instance.demo.public_ip
}