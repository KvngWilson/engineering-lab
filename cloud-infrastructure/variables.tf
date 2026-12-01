variable "node_image" {
  description = "kind node image; update with a tested digest for reproducibility."
  type        = string
  default     = "kindest/node:v1.32.2"
}
