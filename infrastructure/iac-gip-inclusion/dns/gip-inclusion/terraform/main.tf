terraform {
  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = ">= 2.55.0"
    }
  }
  required_version = ">= 1.10"
}

module "dns-gip-inclusion" {
  source = "../../../../_modules/dns/records/terraform"

  scw_region     = var.scw_region
  scw_zone       = var.scw_zone
  scw_project_id = data.scaleway_account_project.iac_gip_inclusion.project_id

  records = {
    "accueil-plateforme" = {
      name = "accueil.plateforme"
      data = "novarw2u9ckv-plateforme-accueil.functions.fnc.fr-par.scw.cloud."
      type = "CNAME"
      ttl  = 10800
    },
    # TXT record for Anthropic
    "anthropic-domain-verification-5r5qm2" = {
      name = "@",
      data = "anthropic-domain-verification-5r5qm2=NgNO6ah1BWhD61zRJ0Qd71fvJ",
      type = "TXT",
    },
    "attio-domain-verification" = {
      name = ""
      data = "attio-domain-verification=E0JJRAACK295CWRVJG71W300"
      type = "TXT"
    },
    "autometa" = {
      name = "autometa"
      data = "matometa.osc-fr1.scalingo.io."
      type = "CNAME"
      ttl  = 10800
    },
    "bitwarden" = {
      name = "bitwarden"
      data = "bitwarden.inclusion.cloud-ed.fr."
      type = "CNAME"
    },
    "bitwarden-claim" = {
      name = "",
      data = "bw=tgMDzoy74m0ngfaX5xouwsVkSOY5a01oFeTxccq4rbct",
      type = "TXT"
    },
    "cal" = {
      name = "cal"
      data = "novarw2u9ckv-tymeslot.functions.fnc.fr-par.scw.cloud."
      type = "CNAME"
      ttl  = 10800
    },
    "ciso" = {
      name = "ciso"
      data = "51.15.213.160"
      type = "A"
    },
    "connect" = {
      name = "connect"
      data = "domain.par.clever-cloud.com."
      type = "CNAME"
    },
    "cle-nir" = {
      name = "cle-nir"
      data = "calculette-nir-production.osc-fr1.scalingo.io."
      type = "CNAME"
    },
    "etudes" = {
      name = "etudes"
      data = "cname.tally.so."
      type = "CNAME"
      ttl  = 10800
    },
    "explorations-nova" = {
      name = "explorations-nova"
      data = "novarw2u9ckv-explorations.functions.fnc.fr-par.scw.cloud."
      type = "CNAME"
      ttl  = 10800
    },
    "formulaires" = {
      name = "formulaires"
      data = "fagerh.osc-fr1.scalingo.io."
      type = "CNAME"
    },
    # TXT record for Google Search Console auth
    "google-site-verification-eIGx2" = {
      name = ""
      data = "google-site-verification=eIGx2V2dBtT3Ix4xPGvkEicTf3BR8VP744PzOVmosLM"
      type = "TXT"
    },
    # TXT record for Riot auth
    "google-site-verification-YGht5" = {
      name = ""
      data = "google-site-verification=YGht5JTr0ujMA6cSZrZ9ysejKIn4ESV0v_ZQHL0hPqE"
      type = "TXT"
    },
    "google-workspace-key" = {
      name = "tpqsxaxytsb6"
      data = "gv-wnkxgmqxqqr3tm.dv.googlehosted.com."
      type = "CNAME"
      ttl  = 10800
    }
    "matomo" = {
      name = "matomo"
      data = "inclusion-matomo-production.osc-secnum-fr1.scalingo.io."
      type = "CNAME"
    }
    "notion-dcv.pages" = {
      name = "_notion-dcv.pages"
      data = "1295f321-b604-81f8-8544-007038d42424"
      type = "TXT"
    },
    "ns0" = {
      name = ""
      data = "ns0.dom.scw.cloud."
      type = "NS"
      ttl  = 1800
    },
    "ns1" = {
      name = ""
      data = "ns1.dom.scw.cloud."
      type = "NS"
      ttl  = 1800
    },
    "pages" = {
      name = "pages"
      data = "external.notion.site."
      type = "CNAME"
    },
    "pont-rdv" = {
      name = "pont-rdv"
      data = "novarw2u9ckv-rdvsp-bridging.functions.fnc.fr-par.scw.cloud."
      type = "CNAME"
      ttl  = 10800
    },
    "staging-connect" = {
      name = "staging.connect"
      data = "domain.par.clever-cloud.com."
      type = "CNAME"
    },
    "staging-statistiques" = {
      name = "staging.statistiques"
      data = "864ad022-99c1-4de3-bf18-850f2a689e19.svc.edge.scw.cloud."
      type = "CNAME"
      ttl  = 10800
    },
    "statistiques" = {
      name = "statistiques"
      data = "2c42d742-9926-4bc2-915b-fcee66bae145.svc.edge.scw.cloud."
      type = "CNAME"
      ttl  = 10800
    },
    "website" = {
      name = ""
      data = "site-institutionnel-2025-proxy.osc-fr1.scalingo.io."
      type = "ALIAS"
    },
    "yes-we-hack-sso-domain-verification" = {
      name = ""
      data = "J28lToSM=7014e4ab9752123ff3d3d8e43c975a98"
      type = "TXT"
    },
  }
}
