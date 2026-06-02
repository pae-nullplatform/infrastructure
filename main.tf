###############################################################################
# EKS Config
################################################################################
module "eks" {
  source                  = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/eks?ref=v3.5.1"
  aws_subnets_private_ids = ["subnet-0fae053a33dd05f6b", "subnet-05a1b51a391a8c5f6"]
  aws_vpc_vpc_id          = "vpc-09d4c5c7d312bf967"
  name                    = var.cluster_name
  kubernetes_version      = "1.34"
  use_auto_mode           = false
  endpoint_public_access       = var.endpoint_public_access
  endpoint_private_access      = var.endpoint_private_access
  endpoint_public_access_cidrs = var.endpoint_public_access_cidrs
  additional_network_cidrs     = ["100.17.0.0/16"]
  encryption_config = {
    provider_key_arn = "arn:aws:kms:us-east-1:235494813897:key/5d7dc04b-69e1-4ea4-9385-a891d61468f4"
  }
  authentication_mode = "API_AND_CONFIG_MAP"
}

###############################################################################
# DNS Config
################################################################################
module "dns" {
  source      = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/dns?ref=v3.5.1"
  domain_name = var.domain_name
  vpc_id      = "vpc-09d4c5c7d312bf967"
}

###############################################################################
# ACM Config
################################################################################
module "acm" {
  source      = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/acm?ref=v3.5.1"
  domain_name = var.domain_name
  zone_id     = module.dns.public_zone_id
}

# ###############################################################################
# # WAF Config
# ################################################################################
# resource "aws_wafv2_web_acl" "main" {
#   name        = "${var.cluster_name}-waf"
#   description = "WAF for public ALB"
#   scope       = "REGIONAL"
#
#   default_action {
#     allow {}
#   }
#
#   rule {
#     name     = "AWSManagedRulesCommonRuleSet"
#     priority = 1
#     override_action {
#       none {}
#     }
#     statement {
#       managed_rule_group_statement {
#         name        = "AWSManagedRulesCommonRuleSet"
#         vendor_name = "AWS"
#       }
#     }
#     visibility_config {
#       cloudwatch_metrics_enabled = true
#       metric_name                = "CommonRuleSetMetric"
#       sampled_requests_enabled   = true
#     }
#   }
#
#   rule {
#     name     = "AWSManagedRulesKnownBadInputsRuleSet"
#     priority = 2
#     override_action {
#       none {}
#     }
#     statement {
#       managed_rule_group_statement {
#         name        = "AWSManagedRulesKnownBadInputsRuleSet"
#         vendor_name = "AWS"
#       }
#     }
#     visibility_config {
#       cloudwatch_metrics_enabled = true
#       metric_name                = "KnownBadInputsMetric"
#       sampled_requests_enabled   = true
#     }
#   }
#
#   rule {
#     name     = "AWSManagedRulesAmazonIpReputationList"
#     priority = 3
#     override_action {
#       none {}
#     }
#     statement {
#       managed_rule_group_statement {
#         name        = "AWSManagedRulesAmazonIpReputationList"
#         vendor_name = "AWS"
#       }
#     }
#     visibility_config {
#       cloudwatch_metrics_enabled = true
#       metric_name                = "IpReputationMetric"
#       sampled_requests_enabled   = true
#     }
#   }
#
#   visibility_config {
#     cloudwatch_metrics_enabled = true
#     metric_name                = "${var.cluster_name}-waf"
#     sampled_requests_enabled   = true
#   }
# }


###############################################################################
# Code Repository
################################################################################
module "nullplatform_code_repository" {
  source                 = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/code_repository?ref=v3.5.1"
  nrn                    = var.nrn
  git_provider           = "github"
  github_installation_id = var.github_installation_id
  github_organization    = var.github_organization
}

###############################################################################
# Cloud Providers Config
################################################################################
module "nullplatform_cloud_provider" {
  source                 = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/cloud/aws/cloud?ref=v3.5.1"
  domain_name            = var.domain_name
  hosted_private_zone_id = module.dns.private_zone_id
  hosted_public_zone_id  = module.dns.public_zone_id
  nrn                    = var.nrn
}

###############################################################################
# Asset Repository
################################################################################
module "ecr_iam" {
  source                    = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/iam/ecr?ref=v3.5.1"
  cluster_name              = module.eks.eks_cluster_name
  enable_cross_account_pull = true
  pull_account_ids          = ["017328201569", "763132995394"]
}

module "nullplatform_asset_repository" {
  source                           = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/asset/ecr?ref=v3.5.1"
  nrn                              = var.nrn
  application_role_arn             = module.ecr_iam.application_role_arn
  build_workflow_access_key_id     = module.ecr_iam.build_workflow_access_key_id
  build_workflow_access_key_secret = module.ecr_iam.build_workflow_access_key_secret

  depends_on = [module.ecr_iam]
}

###############################################################################
# Dimensions
################################################################################
module "nullplatform_dimension" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/dimension?ref=v3.5.1"
  nrn    = var.nrn
  name   = "scope"
}

module "dimension_value_production" {
  source       = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/dimension_value?ref=v3.5.1"
  dimension_id = module.nullplatform_dimension.id
  name         = "production"
  nrn          = var.nrn
}

module "dimension_value_staging" {
  source       = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/dimension_value?ref=v3.5.1"
  dimension_id = module.nullplatform_dimension.id
  name         = "staging"
  nrn          = var.nrn
}

module "dimension_value_development" {
  source       = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/dimension_value?ref=v3.5.1"
  dimension_id = module.nullplatform_dimension.id
  name         = "development"
  nrn          = var.nrn
}

##############################################################################
#Nullplatform Base
###############################################################################
module "nullplatform_base" {
  source                                = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/base?ref=v3.5.1"
  np_api_key                            = var.np_api_key
  k8s_provider                          = var.k8s_provider
  gateway_enabled                       = true
  gateway_internal_enabled              = true
  tls_required                          = false
  gateway_public_aws_name               = "api-private-gateway-public"
  gateway_internal_aws_name             = "api-private-gateway-private"
  gateway_private_aws_security_group_id = module.base_security.private_gateway_security_group_id
  gateway_public_aws_security_group_id  = module.base_security.public_gateway_security_group_id
  gateway_use_cluster_ip                = true
  # gateway_public_aws_dns_name           = data.aws_lb.public.dns_name
  # gateway_private_aws_dns_name          = data.aws_lb.private.dns_name


  depends_on = [module.eks]
}


module "base_security" {
  source                     = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/security?ref=v3.5.1"
  cluster_name               = var.cluster_name
  cluster_security_group_id  = module.eks.eks_cluster_primary_security_group_id
  gateway_internal_enabled   = true
  additional_network_cidrs   = ["100.17.0.0/16"]
  health_check_rules_enabled = false
  vpc_id                     = "vpc-09d4c5c7d312bf967"
  network_cidr               = "10.16.0.0/16"
}

module "eks_gateway_rules" {
  source = "./modules/eks_gateway_rules_stub"

  name                              = var.cluster_name
  cluster_security_group_id         = module.eks.eks_cluster_primary_security_group_id
  public_gateway_security_group_id  = module.base_security.public_gateway_security_group_id
  private_gateway_security_group_id = module.base_security.private_gateway_security_group_id
  gateway_port                      = 80
  gateways_enabled                  = true
  gateway_internal_enabled          = true
}

###############################################################################
# Gateway SG Egress Rules
# The base_security module creates SGs without egress rules. The AWS provider
# v5+ does not preserve the default allow-all egress, so ALB health checks
# (port 15021) and traffic (port 80) to pods time out without these rules.
################################################################################

resource "aws_vpc_security_group_egress_rule" "public_gateway_to_cluster_health" {
  security_group_id            = module.base_security.public_gateway_security_group_id
  description                  = "Health check from public ALB to cluster pods"
  from_port                    = 15021
  to_port                      = 15021
  ip_protocol                  = "tcp"
  referenced_security_group_id = module.eks.eks_cluster_primary_security_group_id
}

resource "aws_vpc_security_group_egress_rule" "public_gateway_to_cluster_traffic" {
  security_group_id            = module.base_security.public_gateway_security_group_id
  description                  = "Traffic from public ALB to cluster pods"
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = module.eks.eks_cluster_primary_security_group_id
}

resource "aws_vpc_security_group_egress_rule" "private_gateway_to_cluster_health" {
  security_group_id            = module.base_security.private_gateway_security_group_id
  description                  = "Health check from private ALB to cluster pods"
  from_port                    = 15021
  to_port                      = 15021
  ip_protocol                  = "tcp"
  referenced_security_group_id = module.eks.eks_cluster_primary_security_group_id
}

resource "aws_vpc_security_group_egress_rule" "private_gateway_to_cluster_traffic" {
  security_group_id            = module.base_security.private_gateway_security_group_id
  description                  = "Traffic from private ALB to cluster pods"
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = module.eks.eks_cluster_primary_security_group_id
}

###############################################################################
# Prometheus Config
################################################################################
module "nullplatform_prometheus" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/commons/prometheus?ref=v3.5.1"

  depends_on = [module.eks]
}

module "nullplatform_metrics" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/metrics?ref=v3.5.1"
  nrn    = var.nrn

  depends_on = [module.nullplatform_prometheus]
}

module "agent" {
  source                  = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/agent?ref=v3.5.1"
  cluster_name            = var.cluster_name
  nrn                     = var.nrn
  tags_selectors          = var.tags_selectors
  image_tag               = var.image_tag
  aws_iam_role_arn        = module.agent_iam.nullplatform_agent_role_arn
  cloud_provider          = var.cloud_provider
  domain                  = var.domain_name
  dns_type                = var.dns_type
  use_account_slug        = var.use_account_slug
  image_pull_secrets      = var.image_pull_secrets
  service_template        = var.service_template
  initial_ingress_path    = var.initial_ingress_path
  blue_green_ingress_path = var.blue_green_ingress_path
  api_key                 = module.agent_api_key.api_key
  agent_repos_scope = "https://github.com/nullplatform/scopes.git#beta"
  extra_envs = {
    PRIVATE_GATEWAY_NAME = "gateway-private"
    PUBLIC_GATEWAY_NAME  = "gateway-public"
    INGRESS_TYPE         = "istio"
  }
  agent_repos_extra = [
    "https://${var.github_token}@github.com/pae-nullplatform/service.git#main",
    "https://github.com/nullplatform/services.git#feature/istio-native-authz"
  ]


  depends_on = [module.eks]
}

module "scope_definition" {
  source                   = "git::https://github.com/nullplatform/tofu-modules.git///nullplatform/scope_definition?ref=v3.5.1"
  nrn                      = var.nrn
  np_api_key               = var.np_api_key
  service_spec_name        = "AgentScope"
  service_spec_description = "Deployments using agent scopes"

}

module "scope_definition_agent_association" {
  source                   = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/scope_definition_agent_association?ref=v3.5.1"
  nrn                      = var.nrn
  tags_selectors           = var.tags_selectors
  api_key                  = module.scope_definition_agent_association_api_key.api_key
  scope_specification_id   = module.scope_definition.service_specification_id
  scope_specification_slug = module.scope_definition.service_slug
}

module "scope_definition_agent_association_api_key" {
  source             = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/api_key?ref=v3.5.1"
  type               = "scope_notification"
  nrn                = var.nrn
  specification_slug = "k8s"
}
###############################################################################
# AWS Load Balancer Controller
################################################################################

module "aws_load_balancer_controller_iam" {
  source                              = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/iam/aws_load_balancer_controller_iam?ref=v3.5.1"
  cluster_name                        = var.cluster_name
  aws_iam_openid_connect_provider_arn = module.eks.eks_oidc_provider_arn
}

module "aws_load_balancer_controller" {
  source       = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/aws_load_balancer_controller?ref=v3.5.1"
  cluster_name = var.cluster_name
  vpc_id       = "vpc-09d4c5c7d312bf967"

  depends_on = [module.aws_load_balancer_controller_iam]
}

###############################################################################
# Agent IAM
################################################################################

module "agent_iam" {
  source                              = "git::https://github.com/nullplatform/tofu-modules.git///infrastructure/aws/iam/agent?ref=v3.5.1"
  aws_iam_openid_connect_provider_arn = module.eks.eks_oidc_provider_arn
  # additional_policies = {
  #   "nullplatform_rds-postgres_rds_policy" = "arn:aws:iam::235494813897:policy/nullplatform_rds-postgres_rds_policy",
  #   "nullplatform_rds-postgres_rds_sg_policy" = "arn:aws:iam::235494813897:policy/nullplatform_rds-postgres_rds_sg_policy",
  #   "nullplatform_rds-postgres_rds_secretsmanager_policy" = "arn:aws:iam::235494813897:policy/nullplatform_rds-postgres_rds_secretsmanager_policy"
  # }
  agent_namespace = var.namespace
  cluster_name    = var.cluster_name
}

module "agent_api_key" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/api_key?ref=v3.5.1"
  type   = "agent"
  nrn    = var.nrn
}

module "istio" {
  source       = "git::https://github.com/nullplatform/tofu-modules.git///infrastructure/commons/istio?ref=v3.5.1"
  service_type = "ClusterIP"

  depends_on = [module.eks]
}

module "external_dns_iam" {
  source                              = "git::https://github.com/nullplatform/tofu-modules.git///infrastructure/aws/iam/external_dns?ref=v3.5.1"
  aws_iam_openid_connect_provider_arn = module.eks.eks_oidc_provider_arn
  cluster_name                        = var.cluster_name
  hosted_zone_private_id              = module.dns.private_zone_id
  hosted_zone_public_id               = module.dns.public_zone_id
}

module "external_dns" {
  source            = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/commons/external_dns?ref=v3.5.2"
  aws_region        = var.aws_region
  dns_provider_name = var.dns_provider_name
  domain_filters    = var.domain_name
  aws_iam_role_arn  = module.external_dns_iam.nullplatform_external_dns_role_arn
  zone_id_filter    = module.dns.public_zone_id
  zone_type         = "public"
  policy            = var.policy
  sources           = var.resources
  type              = "public"
  create_namespace  = true
  label_filter = ""

  depends_on = [module.eks]
}

module "external_dns_private" {
  source            = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/commons/external_dns?ref=v3.5.2"
  aws_region        = var.aws_region
  dns_provider_name = var.dns_provider_name
  domain_filters    = var.domain_name
  aws_iam_role_arn  = module.external_dns_iam.nullplatform_external_dns_role_arn
  zone_id_filter    = module.dns.private_zone_id
  zone_type         = "private"
  policy            = var.policy
  sources           = var.resources
  type              = "private"
  create_namespace  = false

  depends_on = [module.eks]
}

###############################################################################
# ALB Data Sources - look up ALBs by name to get their DNS hostnames
# Used by Gateway annotations to configure external-dns targets.
###############################################################################
# data "aws_lb" "public" {
#   name = "k8s-np-test-helm-public"
# }
#
# data "aws_lb" "private" {
#   name = "k8s-np-test-helm-int"
# }


resource "kubernetes_namespace_v1" "gateways" {
  metadata {
    name = "gateways"
  }

  depends_on = [module.eks, module.istio]
}

###############################################################################
# Public ALB (internet-facing)
# - TLS termination via ACM
# - WAF attached
# - Security group from base_security module
# - Backend: Gateway API public gateway (auto-created by Istio)
###############################################################################
resource "kubernetes_ingress_v1" "alb_public" {
  metadata {
    name      = "gateway-alb-public"
    namespace = "gateways"
    annotations = {
      "alb.ingress.kubernetes.io/group.name"         = "k8s-np-test-helm-public"
      "alb.ingress.kubernetes.io/load-balancer-name" = "k8s-np-test-helm-public"
      "alb.ingress.kubernetes.io/scheme"             = "internet-facing"
      "alb.ingress.kubernetes.io/target-type"        = "ip"
      "alb.ingress.kubernetes.io/listen-ports"       = "[{\"HTTP\":80},{\"HTTPS\":443}]"
      "alb.ingress.kubernetes.io/ssl-redirect"       = "443"
      "alb.ingress.kubernetes.io/certificate-arn"    = module.acm.acm_certificate_arn
      #"alb.ingress.kubernetes.io/wafv2-acl-arn"      = aws_wafv2_web_acl.main.arn
      "alb.ingress.kubernetes.io/security-groups"    = module.base_security.public_gateway_security_group_id
      "alb.ingress.kubernetes.io/healthcheck-port"   = "15021"
      "alb.ingress.kubernetes.io/healthcheck-path"   = "/healthz/ready"
      # AUDIT: Deletion protection debe estar habilitado
      "alb.ingress.kubernetes.io/load-balancer-attributes" = "deletion_protection.enabled=true"
      "alb.ingress.kubernetes.io/target-group-attributes"  = "deregistration_delay.timeout_seconds=10"
    }
  }

  spec {
    ingress_class_name = "alb"
    rule {
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "gateway-public-istio"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [module.eks, module.nullplatform_base, module.istio, kubernetes_namespace_v1.gateways]
}

###############################################################################
# Private ALB (internal)
# - TLS termination via ACM
# - WAF attached
# - Security group from base_security module
# - Backend: Gateway API private gateway (auto-created by Istio)
###############################################################################
resource "kubernetes_ingress_v1" "alb_private" {
  metadata {
    name      = "gateway-alb-private"
    namespace = "gateways"
    annotations = {
      "alb.ingress.kubernetes.io/group.name"         = "k8s-np-test-helm-int"
      "alb.ingress.kubernetes.io/load-balancer-name" = "k8s-np-test-helm-int"
      "alb.ingress.kubernetes.io/scheme"             = "internal"
      "alb.ingress.kubernetes.io/target-type"        = "ip"
      "alb.ingress.kubernetes.io/listen-ports"       = "[{\"HTTP\":80},{\"HTTPS\":443}]"
      "alb.ingress.kubernetes.io/ssl-redirect"       = "443"
      "alb.ingress.kubernetes.io/certificate-arn"    = module.acm.acm_certificate_arn
      #"alb.ingress.kubernetes.io/wafv2-acl-arn"      = aws_wafv2_web_acl.main.arn
      "alb.ingress.kubernetes.io/security-groups"    = module.base_security.private_gateway_security_group_id
      "alb.ingress.kubernetes.io/healthcheck-port"   = "15021"
      "alb.ingress.kubernetes.io/healthcheck-path"   = "/healthz/ready"
      # AUDIT: Deletion protection debe estar habilitado
      "alb.ingress.kubernetes.io/load-balancer-attributes" = "deletion_protection.enabled=true"
      "alb.ingress.kubernetes.io/target-group-attributes"  = "deregistration_delay.timeout_seconds=10"
    }
  }

  spec {
    ingress_class_name = "alb"
    rule {
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "gateway-private-istio"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [module.eks, module.nullplatform_base, module.istio, kubernetes_namespace_v1.gateways]
}



# module "backend" {
#   source        = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/backend?ref=v3.5.1"
#   bucket_prefix = var.bucket_prefix
#   aws_region    = var.aws_region
# }
#
#
#
# module "s3_policy" {
#   source     = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/iam/s3?ref=v3.5.1"
#   bucket_id  = module.backend.bucket_name
#   bucket_arn = module.backend.bucket_arn
# }


# # =============================================================================
# # Scope Definition - Static Scope
# # =============================================================================
# module "scope_definition_static_scope" {
#   source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/scope_definition?ref=v3.5.1"
#
#   nrn        = var.nrn
#   np_api_key = var.np_api_key
#
#   service_path             = var.service_path_static_scope
#   service_spec_name        = var.service_spec_name_static_scope
#   service_spec_description = var.service_spec_description_static_scope
#   action_spec_names        = var.action_spec_names_static_scope
#   create_scope_configuration = true
#
#   repository_service_spec      = "https://raw.githubusercontent.com/nullplatform/scopes-static-files/refs/heads"
#   repository_service_spec_branch     = "main"
#   repository_scope_template    = "https://raw.githubusercontent.com/nullplatform/scopes-static-files/refs/heads"
#   repository_scope_template_branch   = "main"
#   repository_action_templates  = "https://raw.githubusercontent.com/nullplatform/scopes-static-files/refs/heads"
#   repository_action_templates_branch = "main"
# }
#
# # =============================================================================
# # Scope Configuration - Static Scope
# # =============================================================================
# module "scope_configuration_static_scope" {
#   source = "git::https://github.com/nullplatform/tofu-modules.git//nullplatform/scope_configuration?ref=v3.5.1"
#
#   nrn                       = var.nrn
#   np_api_key                = var.np_api_key
#   provider_specification_slug = module.scope_definition_static_scope.provider_specification_slug
#   dimensions = {
#     environment = "development"
#   }
#   attributes = {
#     cloud_provider = "aws"
#     provider = {
#       aws_region       = "us-east-1"
#       aws_state_bucket = "tf-state-c3f1865f3f3972f4"
#     }
#     distribution = {
#       aws_distribution = "cloudfront"
#     }
#     network = {
#       aws_network               = "route53"
#       aws_hosted_public_zone_id = module.dns.public_zone_id
#     }
#   }
# }


#MTE3NDg4ODYxNQ==.ak5UT1EzKkB3ZXZpUyZtVldDdzQ9T0tFV3pUeGxRaFA=