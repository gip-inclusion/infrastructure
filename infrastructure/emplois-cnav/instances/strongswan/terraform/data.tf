data "scaleway_account_project" "emplois_cnav" {
  name     = "emplois-cnav"
  provider = scaleway.tmp
}

data "scaleway_vpc_private_network" "strongswan_private_network" {
  name = "emplois-cnav-strongswan-private-network"
}

data "scaleway_vpc_private_network" "kubernetes_private_network" {
  name = "emplois-cnav-kubernetes-private-network"
}

data "scaleway_vpc_public_gateway" "strongswan_public_gateway" {
  name = "strongswan-public-gateway"
}

data "scaleway_secret_version" "cnav_vpn_config" {
  secret_name = "cnav-vpn-config"
  revision    = "latest_enabled"
  project_id  = data.scaleway_account_project.emplois_cnav.id

  # The values of this secret are interpolated into commands run as root by cloud-init and into the swanctl
  # configuration (see locals.tf): fail the plan if one of them could break out of where it is written
  lifecycle {
    postcondition {
      condition = alltrue([
        for value in values(jsondecode(base64decode(self.data))) :
        can(regex("^[A-Za-z0-9][A-Za-z0-9./:@_-]*$", value))
      ])
      error_message = "cnav-vpn-config: every value must start with a letter or a digit and only contain letters, digits and . / : @ _ -"
    }
  }
}

data "scaleway_vpc_public_gateway_ip" "strongswan_public_gateway_ip" {
  ip_id = local.strongswan_public_gateway_ip.id # FIXME
}

data "sops_file" "secrets" {
  source_file = "secrets.enc.yaml"
}
