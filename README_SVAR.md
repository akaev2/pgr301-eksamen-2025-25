# README_SVAR
(vil bare nevne at jeg brukte en ny github bruker fordi jeg ville ikke bruke min egen personlige :) )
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
- API Gateway (prod): `https://njh69b929k.execute-api.eu-west-1.amazonaws.com/Prod/analyze/`
- S3-resultat etter testkall: `s3://kandidat-25-data/midlertidig/comprehend-20251118-075541-a572109a.json`
- Region-notat: Infrastruktur-bucket/state (Terraform) ligger i `eu-north-1`, mens SAM/Comprehend/artefakt-bucket kjører i `eu-west-1`. Workflowene er konfigurert deretter.

## Oppgave 3
- Docker: `sentiment-docker/Dockerfile` er multi-stage (Maven 3.9 + Java 21 bygger JAR, Corretto 21 Alpine runtime på port 8080, non-root user). `.dockerignore` lagt til for å slippe `target/` osv.
- Image-navn/tagger: `${DOCKER_USERNAME}/sentiment-docker:latest` + `${DOCKER_USERNAME}/sentiment-docker:${{ github.sha }}`. En fast `latest` for enkel bruk, og SHA for sporbarhet av artefakt.
- Workflow: `.github/workflows/docker-build.yml` kjører kun på push til `main` og bare når `sentiment-docker/**` (eller selve workflow-fila) endres. Steg: checkout → buildx → login Docker Hub (secrets `DOCKER_USERNAME`, `DOCKER_PASSWORD`) → build/push med build-push-action.
- Sensor: legg til Docker Hub-secrets i repoet ditt med samme navn, og opprett et tomt public/private repo på Docker Hub. Push en endring i `sentiment-docker/` til main, så får du et image i den kontoen.

## Oppgave 4
- Metrics i kode (`sentiment-docker/src/main/java/com/aialpha/sentiment/metrics/SentimentMetrics.java`):
  - Timer: `sentiment.analysis.duration` (tags `company`, `model`) med `Duration.ofMillis` for Bedrock-latens.
  - Gauge: `sentiment.analysis.companies.gauge` via `AtomicInteger`, viser antall selskaper i siste analyse.
  - DistributionSummary: `sentiment.analysis.confidence` (tags `sentiment`, `company`) med histogram og 0–1 forventet verdi.
  - Counter fra før beholdt (`sentiment.analysis.total`). Kalles fra controller slik at alle tre nye metrikker popper ut i CloudWatch.
- Namespace: satt til `kandidat25` i `MetricsConfig.java` (CloudWatch region eu-west-1 matcher Nova/S3-bruk).
- Terraform for observability ligger i `infra-cloudwatch/` (kjør manuelt):
  - Ressurser: SNS topic + e-post-subscription, CloudWatch dashboard med latency/gauge/confidence, alarm på snittlatens > `latency_threshold_seconds`.
  - Variabler: `region` (default eu-west-1), `namespace` (default kandidat25), `alert_email` (obligatorisk), `latency_threshold_seconds` (default 5s – valgt fordi alt over 5s per kall tyder på trøbbel med Bedrock/nett).
  - Kjøring: `terraform init`, `terraform apply -var="alert_email=<din_epost>"` fra `infra-cloudwatch/`. Bekreft e-post fra SNS, og bruk samme namespace i dashboard som i MetricsConfig.
- Skjermbilder (for sensor): legg CloudWatch dashboard, alarm (ALARM-state) og SNS-epost i "media/oppgave4/" og referer til filnavnene.
  - ![CloudWatch dashboard](media/oppgave4/dashboard.png)
  - ![Alarm i ALARM-state](media/oppgave4/alarm.png)
  - ![SNS-epost](media/oppgave4/sns-epost.png)

## Oppgave 5
**Innledning:** KI-assistenter kjennes ut som en ekstra kollega som aldri blir lei. De gir ofte fart, men de kan også introdusere støy. Under er en ærlig vurdering av hvordan dette slår på de tre DevOps-prinsippene vi maser mest om.

**Flyt (Flow):** På den positive siden får man ting gjort raskere. Copilot fyller ut boilerplate, foreslår Kubernetes YAML, og gjør at du hopper rett til "interesting bits". En annen flyt-boost er at assistenten kan forklare API-er eller feilmeldinger uten at du drar ut av editoren. Men KI kan også skape nye flaskehalser: den foreslår ofte "happy path"-kode som ikke tar hensyn til edge cases, og du mister fort tiden du sparte når du må rydde opp. I teamsetting kan volumet av auto-generert kode gjøre code review tyngre; reviewers må bruke tid på å se etter skjulte nedsider (ineffektive queries, manglende idempotens, feil logging). Deployment-syklusen kan også lide hvis folk stoler blindt på forslag og skipper manuell sanity-check før merge. Summen er at flyten blir raskere når teamet har gode guardrails (tests, lint, krav om forklaring i PR), men kan sakke hvis man lar KI styre ufiltrert.

**Feedback:** Assistenter er gode på å skrive tester raskt, og kan foreslå assertions du kanskje glemte. Det gjør feedback-løypa kortere fordi regresjoner fanges tidligere. KI kan også hjelpe med observability: generere Micrometer-snutter, foreslå CloudWatch-queries, eller skrive en rask lokaltest som verifiserer at en alarm skyter. Samtidig må feedback-kjedene tåle mer "ukjent" kode. Du trenger mer automatisert kvalitetssikring (lint, SAST, IaC-policing) fordi du ikke kan stole på at assistenten tenker sikkerhet. AI-generert kode kan ha skjulte dependencies eller uheldige defaults som ikke dukker opp før prod; da er gode dashboards og feature flags avgjørende for rask feedback. Kortversjon: KI kan korte ned feedback hvis du investerer i test/observability, men gjør deg mer sårbar hvis de loopene er svake.

**Kontinuerlig læring og forbedring:** Det er digg å få svar med én gang, men det kan også dytte deg i retning av "cargo cult" – du limer inn kode du ikke helt eier. Når det skjer mister teamet dyp forståelse, og retros blir mer symptom-fokusert ("det krasja", ikke "hvorfor gjorde vi det sånn?"). På den andre siden kan KI være en lærer: den forklarer konsepter i fart, gir små eksempler, og kan foreslå refaktoreringer du ikke hadde tenkt på. For å holde læringen i live bør teamet dele erfaringer ("denne prompten funka bra for Terraform", "denne ga oss en sikkerhetsblemme"), og kanskje kreve at PR beskriver hvorfor forslaget er riktig – ikke bare hva assistenten ga. Nye ferdigheter som trengs: prompt-håndverk, evne til å lese/validerer modell-output kritisk, og en vane for å sjekke kilder. Gjør man det, kan KI øke læringstempoet i stedet for å erstatte det.

**Konklusjon:** KI-assistenter kan gi en enorm turbo på DevOps-prinsippene hvis de brukes bevisst: flyten går fortere, feedback-loopene blir kortere, og man kan lære i høyere takt. Men de introduserer også nye blindsoner – spesielt rundt kvalitetskontroll og eierskap. Oppskriften jeg lander på er enkel: hold strenge automatiske kontroller (tester, policy-as-code), krev menneskelig review med fokus på risiko, del aktivt erfaringer om hva som funker/ikke funker, og bruk KI som sparringspartner, ikke sannhetsvitne.


