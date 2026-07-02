output "cloudfront_domain_name" { value = aws_cloudfront_distribution.frontend.domain_name }
output "distribution_arn" { value = aws_cloudfront_distribution.frontend.arn }
