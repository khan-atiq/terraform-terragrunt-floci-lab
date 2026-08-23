terraform {
  source = "${get_repo_root()}/modules/ec2"
}

dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    public_subnet_ids = ["subnet-mock-public"]
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "security_group" {
  config_path = "../security-group"

  mock_outputs = {
    security_group_id = "sg-mock"
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = {
  name                   = "lab-web-01"
  ami                    = "ami-amazonlinux2023"
  instance_type          = "t3.micro"
  subnet_id              = dependency.vpc.outputs.public_subnet_ids[0]
  vpc_security_group_ids = [dependency.security_group.outputs.security_group_id]

  tags = {
    Role = "web"
  }
}
