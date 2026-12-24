locals {
  vpc_object            = { for k, v in var.tfc_vpc_object : k => v if var.vpc_enabled == true }
  public_subnet_object  = { for k, v in var.tfc_subnet_object : k => v if v.subnet_type == "public" && var.vpc_enabled == true }
  private_subnet_object = { for k, v in var.tfc_subnet_object : k => v if v.subnet_type == "private" && var.vpc_enabled == true }
  igw_object            = { for k, v in var.tfc_vpc_object : k => v if v.igw_enabled == true && var.vpc_enabled == true }
}

resource "aws_vpc" "vpc" {
  for_each   = local.vpc_object
  cidr_block = each.value.vpc_cidr
  enable_dns_support   = each.value.enable_dns_support
  enable_dns_hostnames = each.value.enable_dns_hostnames
  tags = {
    Name = each.value.vpc_name
  }
}

resource "aws_subnet" "public_subnet" {
  for_each                = local.public_subnet_object
  cidr_block              = each.value.subnet_cidr
  vpc_id                  = aws_vpc.vpc[each.value.vpc_key].id
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = each.value.map_public_ip_on_launch
  tags = {
    Name = "${each.value.subnet_name}-public"
    "kubernetes.io/role/elb" = "1"
  }
}
resource "aws_subnet" "private_subnet" {
  for_each                = local.private_subnet_object
  cidr_block              = each.value.subnet_cidr
  vpc_id                  = aws_vpc.vpc[each.value.vpc_key].id
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = each.value.map_public_ip_on_launch
  tags = {
    Name = "${each.value.subnet_name}-private"
    "kubernetes.io/role/internal-elb" = "1"
  }
}

resource "aws_internet_gateway" "igw" {
  for_each = local.igw_object
  vpc_id   = aws_vpc.vpc[each.key].id
  tags = {
    Name = "${each.value.vpc_name}-igw"
  }
}

resource "aws_route_table" "public_rt" {
  for_each = { for k, v in local.public_subnet_object : k => v if contains(keys(local.igw_object), v.vpc_key) }
  vpc_id   = aws_vpc.vpc[each.value.vpc_key].id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw[each.value.vpc_key].id
  }
  tags = {
    Name = "${each.value.subnet_name}-public-rt"
  }
}

resource "aws_route_table_association" "public_rt_assoc" {
  for_each       = { for k, v in local.public_subnet_object : k => v if contains(keys(local.igw_object), v.vpc_key) }
  subnet_id      = aws_subnet.public_subnet[each.key].id
  route_table_id = aws_route_table.public_rt[each.key].id
}

resource "aws_eip" "nat_eip" {
  for_each = { for k, v in local.public_subnet_object : k => v if contains(keys(local.igw_object), v.vpc_key) }
  domain   = "vpc"
}

resource "aws_nat_gateway" "nat_gw" {
  for_each      = { for k, v in local.public_subnet_object : k => v if contains(keys(local.igw_object), v.vpc_key) }
  allocation_id = aws_eip.nat_eip[each.key].id
  subnet_id     = aws_subnet.public_subnet[each.key].id
  tags = {
    Name = "${each.value.subnet_name}-nat-gw"
  }
  depends_on = [aws_internet_gateway.igw]
}

resource "aws_route_table" "private_rt" {
  for_each = { for k, v in local.private_subnet_object : k => v if contains(keys(local.igw_object), v.vpc_key) }
  vpc_id   = aws_vpc.vpc[each.value.vpc_key].id
  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = var.nat_gateway_strategies == "single" ? [
      for k, v in aws_nat_gateway.nat_gw : v.id if local.public_subnet_object[k].vpc_key == each.value.vpc_key][0] : [
    for k, v in aws_nat_gateway.nat_gw : v.id if local.public_subnet_object[k].vpc_key == each.value.vpc_key && local.public_subnet_object[k].availability_zone == each.value.availability_zone][0]
  }
  tags = {
    Name = "${each.value.subnet_name}-private-rt"
  }
}

resource "aws_route_table_association" "private_rt_assoc" {
  for_each       = { for k, v in local.private_subnet_object : k => v if contains(keys(local.igw_object), v.vpc_key) }
  subnet_id      = aws_subnet.private_subnet[each.key].id
  route_table_id = aws_route_table.private_rt[each.key].id
}