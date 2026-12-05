environment = "production"

vpc_cidr = "10.1.0.0/16"

availability_zones = [
  "eu-north-1a",
  "eu-north-1b"
]

ami_id = "ami-067e8ebc034c19380"

db_secret_arn = "arn:aws:secretsmanager:eu-north-1:063659476859:secret:white/production/database-bc3VAm"