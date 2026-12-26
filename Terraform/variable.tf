variable "ec2_ami"{
    type=string
    description="EC2 Ami"
}
variable "name_prefix"{
    type=string
    description="Name Prefix"
}
variable "tags"{
    type=map(string)
    description="Tags"
}
variable "instance_type"{
    type="string"
    description="Instance Type"
}
variable "public_key"{
    type="string"
    description="Public key"
}