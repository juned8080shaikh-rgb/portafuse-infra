terraform {
  backend "s3" {
    bucket       = "portafuse-tfstate-16fda22bd0ad10d6719b205460"
    key          = "bootstrap/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}