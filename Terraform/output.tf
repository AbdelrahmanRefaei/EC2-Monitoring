output "ec2_public_ip"{
    value=aws_instance.this.public_ip
}
output "instance_tags"{
    value=aws_instance.this.tags
}
