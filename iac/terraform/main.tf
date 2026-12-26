terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "devops_net" {
  name = "devops-iac-network"
}

resource "docker_image" "frontend_img" {
  name         = "edamhchicha/edamhchicha-4act-frontend:latest"
  keep_locally = true
}

resource "docker_container" "frontend_iac" {
  name  = "frontend-4act-iac"
  image = docker_image.frontend_img.image_id
  ports {
    internal = 80
    external = 4201
  }
  networks_advanced {
    name = docker_network.devops_net.name
  }
}