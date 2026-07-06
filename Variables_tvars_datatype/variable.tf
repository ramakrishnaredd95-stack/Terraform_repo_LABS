variable "rsg_name" {
    default = "rg-tvars-datatype"
}
variable "loc_name" {
 
  default = "canadacentral"
  
    
}
variable "vnet_name" {
    default = "vnet-tvars-datatype"
}
variable "vnet_prefix" {
    default = ["10.0.0.0/16"]
}
variable "subnet_name" {
    default = "subnet-tvars-datatype"
}
variable "subnet_prefix" {
    default = ["10.0.1.0/24"]
}
