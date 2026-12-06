locals {
  kubernetes_users_emails = yamldecode(data.sops_file.secrets.raw)["kubernetes_users_emails"]

  # IAM condition of each application of the cluster reading Secret Manager: the folder it may read
  # (cf. emplois-cnav/secret-manager)
  # - an environment also reads cnav-vpn-config, shared by all of them at the root
  # - `!has(resource.id)` lets through the requests that target no secret (listing): External Secrets Operator
  #   lists to check its credentials and to find a secret by its name. It shows the names, never the values
  kubernetes_secrets_conditions = merge(
    { infrastructure = "resource.name.startsWith('/infrastructure/') || !has(resource.id)" },
    {
      for environment in var.kubernetes_environments :
      environment => "resource.name.startsWith('/${environment}/') || resource.name == '/cnav-vpn-config' || !has(resource.id)"
    },
  )
}
