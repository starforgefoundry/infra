variable "zone_id" {
  type = string
}

variable "public_ingress_host" {
  description = "Hostname the wildcard points at. Null leaves the wildcard out."
  type        = string
  default     = null
}

variable "vps_ipv4" {
  description = "Public address of vps-server"
  type        = string
}

variable "vps_hosts" {
  description = "Hostnames served by the vps cluster. These skip the wildcard."
  type        = set(string)
  default     = []
}

variable "redirects" {
  description = "Hostnames that 301 to another URL, keeping the query string"
  type = map(object({
    host   = string
    target = string
  }))
  default = {}
}
