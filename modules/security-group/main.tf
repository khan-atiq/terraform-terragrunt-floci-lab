resource "aws_security_group" "this" {
  name        = "${var.name}-${var.environment}"
  description = var.description
  vpc_id      = var.vpc_id

  tags = merge(var.common_tags, {
    Name = "${var.name}-${var.environment}"
  })
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = {
    for idx, rule in var.ingress_rules : idx => rule
  }

  security_group_id = aws_security_group.this.id
  description       = each.value.description
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.protocol
  cidr_ipv4         = each.value.cidr_blocks[0]

  lifecycle {
    precondition {
      condition     = length(each.value.cidr_blocks) == 1
      error_message = "Each ingress rule must specify exactly one CIDR block in this module."
    }
  }
}

resource "aws_vpc_security_group_egress_rule" "this" {
  for_each = {
    for idx, rule in var.egress_rules : idx => rule
  }

  security_group_id = aws_security_group.this.id
  description       = each.value.description
  ip_protocol       = each.value.protocol
  cidr_ipv4         = each.value.cidr_blocks[0]

  from_port = each.value.protocol == "-1" ? null : each.value.from_port
  to_port   = each.value.protocol == "-1" ? null : each.value.to_port

  lifecycle {
    precondition {
      condition     = length(each.value.cidr_blocks) == 1
      error_message = "Each egress rule must specify exactly one CIDR block in this module."
    }
  }
}
