terraform {
  required_version = ">= 1.6, < 2.0"
  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "0.13.0"
    }
  }
}
provider "kind" {}
resource "kind_cluster" "lab" {
  name            = "engineering-lab"
  node_image      = var.node_image
  wait_for_ready  = true
  kubeconfig_path = "${path.module}/kubeconfig"
  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"
    node {
      role = "control-plane"
    }
    node {
      role = "worker"
    }
  }
}
output "kubeconfig_path" {
  value = abspath("${path.module}/kubeconfig")
}
