output "slop_bucket" {
  value = tigris_bucket.slop.bucket
}

output "slop_endpoint" {
  value = "${tigris_bucket.slop.bucket}.fly.storage.tigris.dev"
}
