#!/bin/bash
# User data script to automatically download and execute the scripts from S3

# Wait for instance to be fully ready
sleep 30

# Download scripts from S3
aws s3 cp s3://${bucket_name}/helloworld/installscript.sh /home/ec2-user/installscript.sh
aws s3 cp s3://${bucket_name}/helloworld/buildscript.sh /home/ec2-user/buildscript.sh

# Set permissions
chmod +x /home/ec2-user/installscript.sh
chmod +x /home/ec2-user/buildscript.sh

# Change ownership
chown ec2-user:ec2-user /home/ec2-user/*.sh

# Log the download status
echo "Scripts downloaded successfully at $(date)" >> /var/log/user-data.log
