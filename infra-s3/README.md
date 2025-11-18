# infra-s3

Setup for S3-bucket med egen `midlertidig/`-mappe som ryddes automatisk.

## Før du kjører
- Sett ditt bucket-navn: `export TF_VAR_bucket_name=kandidat-25-data` (bytt ut hvis du må)
- Default region er nå `eu-north-1`; endre med `export TF_VAR_aws_region=<din-region>` om du vil noe annet.
- Backend peker på `pgr301-terraform-state` med key `kandidat-25/infra-s3/terraform.tfstate`.

## Kommandoer
```bash
cd infra-s3
terraform init
terraform fmt && terraform validate
terraform plan
terraform apply
```

Lifecycle:
- Filer under `midlertidig/` flyttes til Glacier etter `transition_to_glacier_days` (default 30) og slettes etter `expiration_days` (default 60).
- Alt annet i bucketen rører vi ikke.
