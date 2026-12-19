resource "tigris_bucket" "slop" {
  bucket               = "varuns-slop-assets"
  default_storage_tier = "STANDARD"
  location {
    type    = "single"
    regions = ["sjc"]
  }
}


resource "tigris_bucket_public_access" "slop_public_access" {
  bucket              = tigris_bucket.slop.bucket
  acl                 = "public-read"
  public_list_objects = false
}

resource "tigris_bucket_website_config" "slop_website_config" {
  bucket      = tigris_bucket.slop.bucket
  domain_name = "slop-assets.snare.dev"
}
