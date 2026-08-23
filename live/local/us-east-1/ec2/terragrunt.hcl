include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "envcommon" {
  path   = "${dirname(find_in_parent_folders("root.hcl"))}/_envcommon/ec2.hcl"
  expose = true
}

dependencies {
  paths = ["../vpc", "../security-group"]
}
