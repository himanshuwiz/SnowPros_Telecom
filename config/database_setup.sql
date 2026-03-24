create or replace storage integration s3_storage_integration 
type=external_stage
storage_provider='s3'
enabled=true
storage_aws_role_arn='arn:aws:iam::714932566400:role/hackathon_admin'
storage_allowed_locations=('s3://hcl-telecom-usecase/');

desc integration s3_storage_integration;

