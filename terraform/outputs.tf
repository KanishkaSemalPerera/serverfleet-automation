output "vpc_a_id" {
  value = module.vpc_a.vpc_id
}

output "vpc_b_id" {
  value = module.vpc_b.vpc_id
}

output "peering_id" {
  value = aws_vpc_peering_connection.a_to_b.id
}
