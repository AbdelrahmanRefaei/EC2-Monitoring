output "instance_ip"{
    value=aws_instance.this.id
}
output "instance_tags"{
    value=aws_instance.this.tags
}
