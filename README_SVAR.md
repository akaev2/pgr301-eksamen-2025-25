# README_SVAR

## Oppgave 1
- Terraform ligger i `infra-s3/`, backend mot `kandidat-25-tf-state` i `eu-north-1`, bucket som lages er `kandidat-25-data` med lifecycle på `midlertidig/` (Glacier etter 30, slett etter 60).
- Variabler: `TF_VAR_bucket_name` hvis du vil overstyre, region default `eu-north-1`.
- Outputs: bucketnavn, region, lifecycle-rule-id.
- GitHub Actions: `.github/workflows/terraform-s3.yml` kjører fmt/validate/plan på PR, og fmt/plan/apply på push til main (paths: `infra-s3/**`, `.github/**`). Secrets som trengs: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`, `S3_BUCKET_NAME` (kandidat-25-data).

## Oppgave 2
- SAM-template default: `S3BucketName=kandidat-25-data`.
- Workflow: `.github/workflows/sam-deploy.yml`
  - På PR: `sam validate` + `sam build` (ingen deploy).
  - På push main: `sam validate`, `sam build`, `sam deploy --stack-name aialpha-sam-kandidat-25 --parameter-overrides S3BucketName=$S3_BUCKET_NAME`.
  - Path-filter: `sam-comprehend/**` og `.github/**`.
  - Secrets som må settes i repoet: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION` (bruk `eu-north-1`), `S3_BUCKET_NAME` (kandidat-25-data). Workflow setter også `AWS_DEFAULT_REGION` samme som `AWS_REGION` så `sam validate` ikke feiler på manglende region.
  - Sensor-kjøring: legg inn secrets over, push en commit til main med endring i `sam-comprehend/` eller `.github/` så deployer workflowen. PR mot main vil bare kjøre validate/build.
