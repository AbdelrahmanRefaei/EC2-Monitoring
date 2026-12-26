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
varaible "instance_type"{
    type="string"
    description="Instance Type"
}
varaible "public_key"{
    type="string"
    description="Public key"
}