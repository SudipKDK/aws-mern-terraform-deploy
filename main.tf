resource "aws_key_pair" "app_key" {
  key_name   = "appserver-app-key"
  public_key = file("server-key.pub")
  tags       = { Name = "appserver-key-pair" }
}

module "vpc" {
  source   = "./modules/vpc"
  vpc_cidr = var.vpc_cidr
}

module "sg" {
  source = "./modules/sg"
  vpc_id = module.vpc.vpc_id
}

module "artifacts_bucket" {
  source = "./modules/artifacts_bucket"
}

module "iam" {
  source          = "./modules/iam"
  artifact_bucket = module.artifacts_bucket.bucket_name
}

module "secrets" {
  source     = "./modules/secrets"
  mongo_uri  = var.mongo_uri
  jwt_secret = var.jwt_secret
}

module "alb" {
  source              = "./modules/alb"
  vpc_id              = module.vpc.vpc_id
  public_subnet_ids   = module.vpc.public_subnet_ids
  alb_security_group  = module.sg.alb_sg_id
  acm_certificate_arn = var.acm_certificate_arn
}

module "asg" {
  source                = "./modules/asg"
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  ec2_security_group    = module.sg.ec2_sg_id
  target_group_arn      = module.alb.target_group_arn
  instance_type         = "t3.micro"
  key_name              = aws_key_pair.app_key.key_name
  instance_profile_name = module.iam.instance_profile_name
  aws_region            = var.aws_region
  artifact_bucket       = module.artifacts_bucket.bucket_name
}

module "cloudfront" {
  source                         = "./modules/cloudfront"
  s3_bucket_regional_domain_name = module.s3_frontend.bucket_regional_domain_name
  alb_dns_name                   = module.alb.alb_dns_name
}

module "s3_frontend" {
  source                      = "./modules/S3_frontend"
  cloudfront_distribution_arn = module.cloudfront.distribution_arn
}
