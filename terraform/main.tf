
# ------- terraform/main.tf -------
module "vpc" {
  source = "./modules/vpc"
  
  environment = var.environment
  vpc_cidr    = "10.0.0.0/16"
}

module "security_groups" {
  source = "./modules/security_groups"
  
  environment = var.environment
  vpc_id      = module.vpc.vpc_id
}

module "ec2_instances" {
  source = "./modules/ec2"
  
  environment        = var.environment
  instance_count     = var.instance_count
  instance_type      = var.instance_type
  subnet_id          = module.vpc.public_subnet_id
  security_group_ids = [module.security_groups.web_sg_id]
  key_name           = var.key_name
}