# README_SVAR
(vil bare nevne at jeg brukte en ny github bruker fordi jeg ville ikke bruke min egen personlige :) endringer ble gjort for en mer forklarlig svar)
## Oppgave 1
- Terraform ligger i `infra-s3/` og bruker backend `kandidat-25-tf-state` i eu-north-1 mens selve dataene havner i `kandidat-25-data` med lifecycle der `midlertidig/` sendes til Glacier etter tretti dager og slettes etter seksti samtidig som versjonering og SSE er aktiv  
- Workflowen `.github/workflows/terraform-s3.yml` kjører `terraform init`, `terraform fmt`, `terraform validate`, `terraform plan` og `terraform apply` med path filter og krever secrets `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`, `S3_BUCKET_NAME` der region settes til eu-north-1 så plan og apply slipper 301 feil
#### (VIKTIG)
Det er samme region som state-bucket og derfor nevner jeg for sensor at `AWS_REGION` bør stå til eu-north-1 akkurat her
#### (VIKTIG)

## Oppgave 2
- SAM holder til i `sam-comprehend/` og templaten bruker parameteren `S3BucketName=kandidat-25-data` slik at alt skrives i samme bucket som Terraform  
- Workflowen `.github/workflows/sam-deploy.yml` kjører `sam validate` og `sam build` i pull requests og i main gjør den `sam deploy --stack-name aialpha-sam-kandidat-25 --parameter-overrides S3BucketName=${S3_BUCKET_NAME} --s3-bucket kandidat-25-sam-artifacts-euw1 --capabilities CAPABILITY_IAM` etter at AWS credentials er konfigurert  
- Secrets som må ligge i repoet er `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`, `S3_BUCKET_NAME` og her må region settes til eu-west-1 fordi Comprehend bare finnes der mens artefakt-bucket også står der  
- Når workflowen lykkes svarer API-et på `https://njh69b929k.execute-api.eu-west-1.amazonaws.com/Prod/analyze/` og jeg lagret et testresultat i `s3://kandidat-25-data/midlertidig/comprehend-20251119-051151-16115f0c.json`  
- Kort sagt Terraform og state lever i eu-north-1 og SAM med artefakter i eu-west-1 og README forklarer akkurat den blandingen slik at sensor ikke lurer

## Oppgave 3
- Koden for container ligger i `sentiment-docker/` og `sentiment-docker/Dockerfile` er en multistage variant med Maven 3.9 og Java 21 i første fase og Amazon Corretto 21 Alpine i runtime med non root bruker og port 8080  
- `.dockerignore` passer på at `target/`, `.git` og lignende ikke blir kopiert inn i bygg  
- Workflowen `.github/workflows/docker-build.yml` starter bare når filer under `sentiment-docker/**` endres på main og den setter opp buildx, logger inn i Docker Hub med `DOCKER_USERNAME` og `DOCKER_PASSWORD` og bygger image `${{ secrets.DOCKER_USERNAME }}/sentiment-docker:latest` samt `${{ secrets.DOCKER_USERNAME }}/sentiment-docker:${{ github.sha }}`  
- Sensor trenger bare å sette de to secrets og gjøre en push til main for å se image i Docker Hub

## Oppgave 4
- `SentimentMetrics` registrerer `sentiment.analysis.duration`, `sentiment.analysis.companies.gauge` og `sentiment.analysis.confidence` mens `MetricsConfig` bruker namespace `kandidat25` og CloudWatch klient i eu-west-1  
- Terraform i `infra-cloudwatch/` lager SNS topic og epost subscription, dashboard `sentiment-kandidat25` og alarmen `sentiment-duration-kandidat25-high` som ser på `sentiment.analysis.duration.avg` med variabelen `latency_threshold_seconds` og sender SNS til `alert_email`  
- Jeg testet alarmen ved å kjøre `terraform apply -var="alert_email=<din_epost>" -var="latency_threshold_seconds=0.00001"` og spamme noen analyser via `Invoke-RestMethod` før jeg satte verdien tilbake til 5 og både CloudWatch og mail viste at det funket  
- Dashboardet viser latency, antall selskaper gjennom gauge sammen med `sentiment.analysis.total` og confidence p90  
- Skjermbildene ligger i `media/oppgave4/dashboard.png`, `media/oppgave4/alarm.png` og `media/oppgave4/sns-epost.png` og README lenker til dem så sensor finner dem lett  

![CloudWatch dashboard](media/oppgave4/dashboard.png)  
![Alarm i ALARM-state](media/oppgave4/alarm.png)  
![SNS-epost](media/oppgave4/sns-epost.png)

## Oppgave 5
#### (tror jeg misforsto oppgaven litt men jaja)

### Innledning  
Dette er en kort drøfting av hvordan KI assistanse spiller sammen med de tre DevOps prinsippene Flyt Feedback og Kontinuerlig læring  

### Flyt  
KI kan øke tempo fordi den gir raske forslag til maler for Dockerfile, Terraform og metrics så utvikleren slipper å skrive alt fra scratch og kan levere kjappere  
Samtidig kan den skape nye flaskehalser hvis forslagene ikke kjenner prosjektets regler som regionvalg eller IAM krav og da må teamet ha tydelige guardrails som path filter, policy as code og obligatorisk review for at code review og deploy skal gå smidig  

### Feedback  
Når kode er delvis generert med KI må feedback loopene være ekstra automatiske og nøyaktige så CI jobber som `terraform plan` og `sam validate` samt observability i CloudWatch må være på plass for å fange feil før produksjon  
Automatisert testing og metrics som `sentiment.analysis.duration` med alarm `sentiment-duration-kandidat25-high` gjør at systemet sier fra hvis noe er galt i AI kode tidlig og det forsterker DevOps tanken om rask feedback  

### Kontinuerlig læring  
KI kan hjelpe utviklere å lære nye API raskt ved å foreslå eksempler men teamet må fortsatt validere alt selv og dele kunnskapen gjennom dokumentasjon, reviews og retrospektiv så man ikke mister dybdekunnskap  
Organisasjoner bør bygge ferdigheter rundt å evaluere KI output, følge sikkerhetskrav for secrets og regioner og bruke policy as code for å holde kontroll  

### Konklusjon  
KI verktøy kan støtte Flyt Feedback og Kontinuerlig læring når de kombineres med sterke DevOps rutiner for review, testing og dokumentasjon og jeg ser dem mest som et supplement som sparer tid men krever like mye kontroll som før
