variable "name" {}
variable "cluster_security_group_id" {}
variable "public_gateway_security_group_id" {}
variable "private_gateway_security_group_id" {}
variable "gateway_port"             { default = 80 }
variable "gateways_enabled"         { default = true }
variable "gateway_internal_enabled" { default = false }

resource "aws_vpc_security_group_ingress_rule" "cluster_from_public_gateway" {
  count                        = var.gateways_enabled ? 1 : 0
  security_group_id            = var.cluster_security_group_id
  description                  = "Traffic from public ALB to Istio gateway"
  from_port                    = var.gateway_port
  to_port                      = var.gateway_port
  ip_protocol                  = "tcp"
  referenced_security_group_id = var.public_gateway_security_group_id
}

resource "aws_vpc_security_group_ingress_rule" "cluster_from_private_gateway" {
  count                        = var.gateway_internal_enabled ? 1 : 0
  security_group_id            = var.cluster_security_group_id
  description                  = "Traffic from private ALB to Istio gateway"
  from_port                    = var.gateway_port
  to_port                      = var.gateway_port
  ip_protocol                  = "tcp"
  referenced_security_group_id = var.private_gateway_security_group_id
}
