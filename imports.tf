# Import blocks for existing resources that were created before tofu managed them.
# These prevent "AlreadyExists" errors during apply.

import {
  to = module.eks.module.eks.aws_security_group.cluster[0]
  id = "sg-005065a4e95dd4e1d"
}

import {
  to = module.eks.module.eks.aws_eks_addon.before_compute["eks-pod-identity-agent"]
  id = "api-private:eks-pod-identity-agent"
}

import {
  to = module.eks.module.eks.aws_eks_addon.before_compute["vpc-cni"]
  id = "api-private:vpc-cni"
}

import {
  to = module.eks.module.eks.aws_eks_addon.this["aws-ebs-csi-driver"]
  id = "api-private:aws-ebs-csi-driver"
}

import {
  to = module.eks.module.eks.aws_eks_addon.this["coredns"]
  id = "api-private:coredns"
}

import {
  to = module.eks.module.eks.aws_eks_addon.this["kube-proxy"]
  id = "api-private:kube-proxy"
}

import {
  to = module.eks.module.eks.aws_eks_access_entry.this["cluster_creator"]
  id = "api-private:arn:aws:iam::235494813897:role/aws-reserved/sso.amazonaws.com/AWSReservedSSO_Administrator_cf6f7c1e79f4c2d3"
}

import {
  to = module.eks.module.eks.aws_eks_access_policy_association.this["cluster_creator_admin"]
  id = "api-private#arn:aws:iam::235494813897:role/aws-reserved/sso.amazonaws.com/AWSReservedSSO_Administrator_cf6f7c1e79f4c2d3#arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
}

import {
  to = module.eks.aws_iam_role.ebs_csi_driver
  id = "api-private-ebs-csi-driver"
}

import {
  to = module.eks.aws_iam_role_policy_attachment.ebs_csi_driver
  id = "api-private-ebs-csi-driver/arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}
