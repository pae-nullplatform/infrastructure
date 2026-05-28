terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0.0"
    }
    nullplatform = {
      source  = "nullplatform/nullplatform"
      version = "~> 0.0.76"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.0.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.9.0"
    }
    github = {
      source  = "integrations/github"
      version = ">= 6.0"
    }
  }
}

provider "nullplatform" {
  api_key = var.np_api_key
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile != "" ? var.aws_profile : null
}

provider "kubernetes" {
  host                   = "https://C8AE122EFA5390D9908C00A37C0BA2A3.gr7.us-east-1.eks.amazonaws.com"
  cluster_ca_certificate = base64decode("LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSURCVENDQWUyZ0F3SUJBZ0lJTm90QnNUTWJDMVF3RFFZSktvWklodmNOQVFFTEJRQXdGVEVUTUJFR0ExVUUKQXhNS2EzVmlaWEp1WlhSbGN6QWVGdzB5TmpBMU1UUXhPVEl3TkRoYUZ3MHpOakExTVRFeE9USTFORGhhTUJVeApFekFSQmdOVkJBTVRDbXQxWW1WeWJtVjBaWE13Z2dFaU1BMEdDU3FHU0liM0RRRUJBUVVBQTRJQkR3QXdnZ0VLCkFvSUJBUURSc1FvYlBTYjJ2d3ZCSGtFZGFNZ1hMSjZLTFBXWFdGNHk5SGc2ZW1lMEk0TkprV1MzSUFXTjJ4M08KWHVtd2pBdVY4OFk0K3dmLzlVMi9OZkdTL2RlQXhESmZJTTIwS3plN2tNWWVZMk9iK1RUVW8rTUVLeXU4ME9tbwpzRFRiR25OdEhLdVk5ZGpTaGtnY0lSWEJxcExLZC9UcDg1YUZpRW1WdHp4ZlBEUWVaMXd2WlZqT3F0SkhCckhKCkp6MDN5cjlOR0ZtSkp5OEVCSENNR3lmNUpuS1AzWi8rOFRQbk5HazFVQms5bytSZnZ0V0RjU3RlTkUzdjE2cE0KNnMwSDJCTnBXc3p2MEFXR2FXMjVtL2hSd0dPb0U4MWVsWXMwOUF4QVZrWWF4V1ZhR3QvbVFvK2lvOUxFb2k4VQpINitSYnE2YTM0MGM0d3N6UnJhamVwR3J5V25sQWdNQkFBR2pXVEJYTUE0R0ExVWREd0VCL3dRRUF3SUNwREFQCkJnTlZIUk1CQWY4RUJUQURBUUgvTUIwR0ExVWREZ1FXQkJUUU1mNkFPT0RGUFZXM2RzdVBBeUcrL3NLN1VEQVYKQmdOVkhSRUVEakFNZ2dwcmRXSmxjbTVsZEdWek1BMEdDU3FHU0liM0RRRUJDd1VBQTRJQkFRQWk5WTNKdDlURQp5Tm0xR3RidytMQTJEZ3FMT3dpVkVRRmxwQUtzdHVqL2dkSVltcWdCd3FuRDB2OTVIOWdlaFI5eEV5bWcxUG1ICm52WkNJYmdMWW9TSUxrMjRSUllEZkJPNW9kdVVNdnpZWGQvaDFjVmRnR0ozcjNpOFJnV3p5L0l6RXNsNVFGWUgKUGRsdUgrVk1TY3lGdnpRalNpRVV6R0VUZ2x0clJqK3pxdjNHUlFDc1RMUnJDVmtGenNUbm1iOGNzWFFFVkZ5bApOcXVPTWFtM1RGbjdhQzF4SUg4T1BFTU8wbVdQTzZKcm9SamYxWm9RTjhPYXJUYkI5TmE4eVRFc2dyc0p0WE9kCi9oNVE5c2xDVEo2UUdaYm14R3Izb0NMcFdPQSs2SUVGQnprS1dnM0NEUU9vdWsyczJBQTg0ckhPZUxHaGJBc0UKZVQ3eUZYRm8zOWd3Ci0tLS0tRU5EIENFUlRJRklDQVRFLS0tLS0K")
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "/opt/homebrew/bin/aws"
    args = concat(
      var.aws_profile != "" ? ["--profile", var.aws_profile] : [],
      [
        "eks", "get-token",
        "--cluster-name", "api-private",
        "--region", "us-east-1"
      ]
    )
  }
}

provider "github" {
  # Authenticates with GITHUB_TOKEN env var if var.github_token is empty
  token = var.github_token != "" ? var.github_token : null
  owner = "pae-nullplatform"
}

provider "helm" {
  kubernetes = {
    host                   = "https://C8AE122EFA5390D9908C00A37C0BA2A3.gr7.us-east-1.eks.amazonaws.com"
    cluster_ca_certificate = base64decode("LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSURCVENDQWUyZ0F3SUJBZ0lJTm90QnNUTWJDMVF3RFFZSktvWklodmNOQVFFTEJRQXdGVEVUTUJFR0ExVUUKQXhNS2EzVmlaWEp1WlhSbGN6QWVGdzB5TmpBMU1UUXhPVEl3TkRoYUZ3MHpOakExTVRFeE9USTFORGhhTUJVeApFekFSQmdOVkJBTVRDbXQxWW1WeWJtVjBaWE13Z2dFaU1BMEdDU3FHU0liM0RRRUJBUVVBQTRJQkR3QXdnZ0VLCkFvSUJBUURSc1FvYlBTYjJ2d3ZCSGtFZGFNZ1hMSjZLTFBXWFdGNHk5SGc2ZW1lMEk0TkprV1MzSUFXTjJ4M08KWHVtd2pBdVY4OFk0K3dmLzlVMi9OZkdTL2RlQXhESmZJTTIwS3plN2tNWWVZMk9iK1RUVW8rTUVLeXU4ME9tbwpzRFRiR25OdEhLdVk5ZGpTaGtnY0lSWEJxcExLZC9UcDg1YUZpRW1WdHp4ZlBEUWVaMXd2WlZqT3F0SkhCckhKCkp6MDN5cjlOR0ZtSkp5OEVCSENNR3lmNUpuS1AzWi8rOFRQbk5HazFVQms5bytSZnZ0V0RjU3RlTkUzdjE2cE0KNnMwSDJCTnBXc3p2MEFXR2FXMjVtL2hSd0dPb0U4MWVsWXMwOUF4QVZrWWF4V1ZhR3QvbVFvK2lvOUxFb2k4VQpINitSYnE2YTM0MGM0d3N6UnJhamVwR3J5V25sQWdNQkFBR2pXVEJYTUE0R0ExVWREd0VCL3dRRUF3SUNwREFQCkJnTlZIUk1CQWY4RUJUQURBUUgvTUIwR0ExVWREZ1FXQkJUUU1mNkFPT0RGUFZXM2RzdVBBeUcrL3NLN1VEQVYKQmdOVkhSRUVEakFNZ2dwcmRXSmxjbTVsZEdWek1BMEdDU3FHU0liM0RRRUJDd1VBQTRJQkFRQWk5WTNKdDlURQp5Tm0xR3RidytMQTJEZ3FMT3dpVkVRRmxwQUtzdHVqL2dkSVltcWdCd3FuRDB2OTVIOWdlaFI5eEV5bWcxUG1ICm52WkNJYmdMWW9TSUxrMjRSUllEZkJPNW9kdVVNdnpZWGQvaDFjVmRnR0ozcjNpOFJnV3p5L0l6RXNsNVFGWUgKUGRsdUgrVk1TY3lGdnpRalNpRVV6R0VUZ2x0clJqK3pxdjNHUlFDc1RMUnJDVmtGenNUbm1iOGNzWFFFVkZ5bApOcXVPTWFtM1RGbjdhQzF4SUg4T1BFTU8wbVdQTzZKcm9SamYxWm9RTjhPYXJUYkI5TmE4eVRFc2dyc0p0WE9kCi9oNVE5c2xDVEo2UUdaYm14R3Izb0NMcFdPQSs2SUVGQnprS1dnM0NEUU9vdWsyczJBQTg0ckhPZUxHaGJBc0UKZVQ3eUZYRm8zOWd3Ci0tLS0tRU5EIENFUlRJRklDQVRFLS0tLS0K")
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "/opt/homebrew/bin/aws"
      args = concat(
        var.aws_profile != "" ? ["--profile", var.aws_profile] : [],
        [
          "eks", "get-token",
          "--cluster-name", "api-private",
          "--region", "us-east-1"
        ]
      )
    }
  }
}