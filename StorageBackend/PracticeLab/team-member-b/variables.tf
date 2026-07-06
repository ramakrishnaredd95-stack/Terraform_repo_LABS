variable "environment" {
  type        = string
  default     = "dev"
  description = "Environment name"
}

variable "location" {
  type        = string
  default     = "canadacentral"
  description = "Azure region"
}

variable "team_member" {
  type        = string
  default     = "team-a"
  description = "Team member identifier"
}
