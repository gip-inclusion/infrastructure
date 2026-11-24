terraform {
  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = ">= 2.55.0"
    }
  }
  required_version = ">= 1.10"
}

/*
  We use a dedicated project for the Terraform state bucket to prevent
  Terraform from accessing buckets from the default project.
*/

resource "scaleway_object_bucket" "gip_inclusion_terraform_state" {
  provider = scaleway
  name     = "gip-inclusion-state"
  versioning { enabled = true }
}

resource "scaleway_object_bucket_acl" "state_bucket_acl" {
  bucket = scaleway_object_bucket.gip_inclusion_terraform_state.id
  acl    = "private"
}

resource "scaleway_object_bucket_policy" "state_bucket_policy" {
  # Configure bucket before to set a restrictive policy.
  depends_on = [scaleway_object_bucket_acl.state_bucket_acl]
  bucket     = scaleway_object_bucket.gip_inclusion_terraform_state.id
  policy = jsonencode(
    {
      Version = "2023-04-17",
      Statement = [
        {
          Sid    = "Allow Terraform CI to read and write state",
          Effect = "Allow",
          Principal = {
            SCW = [
              "application_id:${data.scaleway_iam_application.terraform_ci.id}",
            ]
          },
          Action = [
            # Bucket
            "s3:GetBucketAcl",
            "s3:GetBucketCORS",
            "s3:GetBucketLocation",
            "s3:GetBucketObjectLockConfiguration",
            "s3:GetBucketTagging",
            "s3:GetBucketVersioning",
            "s3:GetBucketWebsite",
            "s3:GetLifecycleConfiguration",
            "s3:ListBucket",
            # Objects
            "s3:GetObject",
            "s3:PutObject",
          ]
          Resource = [
            scaleway_object_bucket.gip_inclusion_terraform_state.name,
            "${scaleway_object_bucket.gip_inclusion_terraform_state.name}/*"
          ]
        },
        {
          Sid    = "Allow authorized developers to access the state bucket",
          Effect = "Allow",
          Principal = {
            SCW = concat(
              [
                "user_id:0dc15a0f-cd88-4b91-ae03-edb8d6b98ee0",
                "user_id:af8550ab-16fb-4f00-91fa-913a922fd754",
                "user_id:c10ec0b8-a110-4d2e-85a2-f896ce77dfd1",
                "user_id:c869faa9-335e-4463-b16c-0d3b26870786",
              ],
              local.secu_analyse_repo_admins_prefixed_user_ids,
            ),
          },
          Action = [
            "s3:GetBucketAcl",
            "s3:GetBucketCORS",
            "s3:GetBucketLocation",
            "s3:GetBucketObjectLockConfiguration",
            "s3:GetBucketTagging",
            "s3:GetBucketVersioning",
            "s3:GetBucketWebsite",
            "s3:GetLifecycleConfiguration",
            "s3:ListBucket",
            "s3:ListBucketVersions",
          ]
          Resource = [
            scaleway_object_bucket.gip_inclusion_terraform_state.name,
          ]
        },
        {
          Sid    = "Allow emplois-cnav developers to read and write states relative to the emplois-cnav project",
          Effect = "Allow",
          Principal = {
            SCW = [
              "user_id:0dc15a0f-cd88-4b91-ae03-edb8d6b98ee0",
              "user_id:c10ec0b8-a110-4d2e-85a2-f896ce77dfd1",
            ]
          },
          Action = [
            "s3:GetObject",
            "s3:PutObject",
          ]
          Resource = [
            "${scaleway_object_bucket.gip_inclusion_terraform_state.name}/emplois-cnav/*"
          ]
        },
        {
          Sid    = "Temporary access to allow some developers to read and write states relative to new resources in iac-gip-inclusion project",
          Effect = "Allow",
          Principal = {
            SCW = [
              "user_id:c10ec0b8-a110-4d2e-85a2-f896ce77dfd1",
              "user_id:c869faa9-335e-4463-b16c-0d3b26870786",
            ]
          },
          Action = [
            "s3:GetObject",
            "s3:PutObject",
          ]
          Resource = [
            "${scaleway_object_bucket.gip_inclusion_terraform_state.name}/iac-gip-inclusion/database/*",
            "${scaleway_object_bucket.gip_inclusion_terraform_state.name}/iac-gip-inclusion/iam/*",
            "${scaleway_object_bucket.gip_inclusion_terraform_state.name}/iac-gip-inclusion/kubernetes/*",
            "${scaleway_object_bucket.gip_inclusion_terraform_state.name}/iac-gip-inclusion/network/*",
            "${scaleway_object_bucket.gip_inclusion_terraform_state.name}/iac-gip-inclusion/secret-manager/*",
          ]
        },
        {
          Sid    = "Allow members of secu-analyse-repo-admins to read and write states for their project",
          Effect = "Allow",
          Principal = {
            SCW = local.secu_analyse_repo_admins_prefixed_user_ids,
          },
          Action = [
            "s3:GetObject",
            "s3:PutObject",
          ]
          Resource = [
            "${scaleway_object_bucket.gip_inclusion_terraform_state.name}/secu-analyse-repo/*"
          ]
        },
      ]
    }
  )
}
