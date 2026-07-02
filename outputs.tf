output "frontend_url" {
  value       = "https://${module.cloudfront.cloudfront_domain_name}"
  description = "React app URL (CloudFront)"
}

output "alb_url" {
  value       = "https://${module.alb.alb_dns_name}"
  description = "Backend ALB URL (for debugging)"
}

output "artifacts_bucket" {
  value       = module.artifacts_bucket.bucket_name
  description = "Upload backend.tar.gz here before applying"
}

output "frontend_bucket" {
  value       = module.s3_frontend.bucket_name
  description = "Upload React build here after applying"
}

output "nat_public_ip" {
  value       = module.vpc.nat_public_ip
  description = "Whitelist this IP in MongoDB Atlas Network Access"
}
