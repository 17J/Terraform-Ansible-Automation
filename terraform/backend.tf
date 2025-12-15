
# ------- terraform/backend.tf -------
terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket"
    key            = "poc/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}