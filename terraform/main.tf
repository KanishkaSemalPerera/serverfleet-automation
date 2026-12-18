module "vpc_a" {
  source      = "./modules/vpc"
  name        = "vpc-a"
  cidr        = "10.10.0.0/16"
  subnet_cidr = "10.10.1.0/24"
}

module "vpc_b" {
  source      = "./modules/vpc"
  name        = "vpc-b"
  cidr        = "10.20.0.0/16"
  subnet_cidr = "10.20.1.0/24"
}

resource "aws_vpc_peering_connection" "a_to_b" {
  vpc_id      = module.vpc_a.vpc_id
  peer_vpc_id = module.vpc_b.vpc_id
  auto_accept = true
  tags        = { Name = "vpc-a-to-vpc-b" }
}
