terraform {
  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = ">= 2.55.0"
    }
  }
  required_version = ">= 1.10"
}

# Autometa's voice mode: transcription by the hosted Whisper model of Generative APIs
resource "scaleway_iam_application" "autometa_speech" {
  name        = "autometa-speech"
  description = var.managed
}

resource "scaleway_iam_policy" "autometa_speech" {
  name           = "autometa-speech"
  description    = var.managed
  application_id = scaleway_iam_application.autometa_speech.id
  rule {
    project_ids          = [data.scaleway_account_project.nova.project_id]
    permission_set_names = ["GenerativeApisModelAccess"]
  }
}
