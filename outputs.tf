output "ec2_public_ip" {
  value = aws_instance.web.public_ip
}

output "vpc_id" {
  value = data.aws_vpc.selected.id
}

output "subnet_id" {
  value = data.aws_subnets.selected.ids[0]
}

output "ami_id" {
  value = data.aws_ami.amazon_linux.id
}
