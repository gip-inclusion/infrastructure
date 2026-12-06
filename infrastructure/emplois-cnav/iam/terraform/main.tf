terraform {
  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = ">= 2.60.0"
    }
    sops = {
      source  = "carlpett/sops"
      version = ">= 1.4"
    }
  }
  required_version = ">= 1.10"
}

# Group of users allowed to access the Kubernetes cluster.
# Members are resolved from emails listed in the SOPS-encrypted secrets, iterated with count instead of
# for_each: Terraform forbids for_each on sensitive collections, as instance keys would leak the emails
# in plans and CI logs of this public repository.
resource "scaleway_iam_group" "kubernetes_users" {
  name            = "emplois-cnav-kubernetes-users"
  description     = var.managed
  organization_id = data.scaleway_account_project.emplois_cnav.organization_id
  user_ids        = data.scaleway_iam_user.kubernetes_users[*].id
}

# Policy for retrieving the kubeconfig and reading cluster resources.
resource "scaleway_iam_policy" "kubernetes_users" {
  name        = "emplois-cnav-kubernetes-users"
  description = var.managed
  group_id    = scaleway_iam_group.kubernetes_users.id
  rule {
    permission_set_names = [
      "KubernetesFullAccess",
      "KubernetesSystemMastersGroupAccess",
    ]
    project_ids = [data.scaleway_account_project.emplois_cnav.id]
  }
}

resource "scaleway_iam_ssh_key" "leo" {
  name       = "leo"
  public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKEL9IfV8A/AssY0xT7MamKHag/x5U5SKuSf7fFw+kP5"
}

resource "scaleway_iam_ssh_key" "leo_rsa" {
  name       = "leo-rsa"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC2zhD56mL9suju4sXrge87ESpQgaQmZsgPas7rVmDCX+WKAbZEiMrro7qERho+pTaq5IpC3JEUUTPHriIMKQoWi3+IDANPcZwcVc6LOtGp3LHlDM9OBe/4nduUjMfhE2u1Bf01ekMLGUWDe4q6yEFF4jsDsWt46062TXUWZvY2PUzxkKVbJ7/D/xu7oXoBV6tb+0fnvLXof7nZ2HlBAfo2uoKF9sNeyfBhKE5naeqYsSw0CCB4qxDxsftRYg1vn1xb8CD/8fN3+c1t1naLLML18MkZdQepqVA0fK2gEpJncVuWFIQtb55fqrQNorpC3YoIkQ9ArzGmSdPfZv1j5cRoUmM62sMiijvuaQAUk32LCtFd16Qo8Gyrhfifm/6lY2GzO1loEwPxNyE9zXOuuxJHEBFX2sFza/Ze/5nX5AxYHtLhq1uHWkOrYqZIlTgnBJkjwCFj0trjLRShtD+SfAqnRgjlbzNtCBF1z+0SabVAvygug0dbeBEhVf6w7UZ/GqLO7+TCZF7d3Z1JS6afsN319yMH3VNl4U7H1q+jU1HYcR2SusTribV9dx52186hFOpDeV9rRGIbSrGrB4m4q1UFxyFZ595VeaXWdDIX/z5X3YGRoTYaWYHOHNHMPL7U1OC9sZke86TPYjUgUGvrRifDW7F4iOoJLpvE/YvqrrXR1Q=="
}

resource "scaleway_iam_ssh_key" "xavier" {
  name       = "xavier"
  public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP74cO0JuO+nNmeS4MfiafzyyYvkub4Lw56fUWhKnHdK"
}

# Legacy Kubernetes cluster IAM Application
# Used by External Secrets Operator and for pulling images from Container Registry: its single API key reads the
# secrets of every environment and sits in the image pull secret of every namespace
# FIXME(leo): delete it with its policy once the cluster uses the applications below
resource "scaleway_iam_application" "kubernetes" {
  name            = "emplois-cnav-kubernetes"
  description     = var.managed
  organization_id = data.scaleway_account_project.emplois_cnav.organization_id
}

# Kubernetes cluster - Policy for reading secrets and pulling container images
resource "scaleway_iam_policy" "kubernetes_readonly" {
  name           = "emplois-cnav-kubernetes-readonly"
  application_id = scaleway_iam_application.kubernetes.id
  rule {
    permission_set_names = ["SecretManagerReadOnly", "SecretManagerSecretAccess", "ContainerRegistryReadOnly"]
    project_ids          = [data.scaleway_account_project.emplois_cnav.id]
  }
}

# Kubernetes cluster - IAM Applications reading Secret Manager: one for the cluster components (infrastructure)
# and one per environment
# External Secrets Operator uses their API keys: each one only reads the secrets of its own folder, so that an
# environment cannot read the secrets of another one
# The API keys must be created manually via Scaleway console to avoid storing secrets in Terraform state
# See emplois-cnav-ops README for bootstrap instructions
resource "scaleway_iam_application" "kubernetes_secrets" {
  for_each = local.kubernetes_secrets_conditions

  name            = "emplois-cnav-kubernetes-secrets-${each.key}"
  description     = var.managed
  organization_id = data.scaleway_account_project.emplois_cnav.organization_id
}

resource "scaleway_iam_policy" "kubernetes_secrets" {
  for_each = local.kubernetes_secrets_conditions

  name           = "emplois-cnav-kubernetes-secrets-${each.key}"
  description    = var.managed
  application_id = scaleway_iam_application.kubernetes_secrets[each.key].id
  rule {
    permission_set_names = ["SecretManagerReadOnly", "SecretManagerSecretAccess"]
    project_ids          = [data.scaleway_account_project.emplois_cnav.id]
    condition            = each.value
  }
}

# Kubernetes cluster - IAM Application pulling the images from the Container Registry
# Its API key is the image pull secret of the application namespaces: it gives no access to Secret Manager
# The API key must be created manually via Scaleway console to avoid storing secrets in Terraform state
resource "scaleway_iam_application" "kubernetes_registry" {
  name            = "emplois-cnav-kubernetes-registry"
  description     = var.managed
  organization_id = data.scaleway_account_project.emplois_cnav.organization_id
}

resource "scaleway_iam_policy" "kubernetes_registry" {
  name           = "emplois-cnav-kubernetes-registry"
  description    = var.managed
  application_id = scaleway_iam_application.kubernetes_registry.id
  rule {
    permission_set_names = ["ContainerRegistryReadOnly"]
    project_ids          = [data.scaleway_account_project.emplois_cnav.id]
  }
}

# API-Relay CI IAM Application
# The CI of api-relay-cnav pushes the application images to the Container Registry.
# The API Key of this app must be managed manually on Scaleway's console and stored as the
# SCW_REGISTRY_SECRET_KEY secret of the gip-inclusion/api-relay-cnav GitHub repository.
resource "scaleway_iam_application" "api_relay_ci" {
  name            = "emplois-cnav-api-relay-ci"
  description     = var.managed
  organization_id = data.scaleway_account_project.emplois_cnav.organization_id
}

# API-Relay CI - Policy for pushing container images
resource "scaleway_iam_policy" "api_relay_ci_registry" {
  name           = "emplois-cnav-api-relay-ci-registry"
  description    = var.managed
  application_id = scaleway_iam_application.api_relay_ci.id
  rule {
    permission_set_names = ["ContainerRegistryFullAccess"]
    project_ids          = [data.scaleway_account_project.emplois_cnav.id]
  }
}
