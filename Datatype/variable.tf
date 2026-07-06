variable "rsg_name" {
    type = list(string)

    description = "multiple resource groups"
    
}
variable "loc_name" {

  type = list(string)
  default = ["East US", "North Europe", "East Asia"]
  description = "multiple locations"

  # type = map
  # default = {
  #   "US" = "East US",
  #   "EU" = "North Europe",
  #   "AS" = "East Asia"
  # }
  
}

