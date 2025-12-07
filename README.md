# Azure IaC & CI/CD 학습 프로젝트

Azure 클라우드 인프라를 IaC(Infrastructure as Code)와 CI/CD로 구현하는 학습용 프로젝트입니다.

## 프로젝트 구조

```
├── web-app/                    # React 프론트엔드 (Azure Web App)
│   ├── public/
│   ├── src/
│   │   ├── App.js
│   │   └── index.js
│   └── package.json
│
├── function-app-1/             # C# Azure Function (API용)
│   ├── HelloWorld.cs
│   ├── Program.cs
│   ├── FunctionApp1.csproj
│   └── host.json
│
├── function-app-2/             # C# Azure Function (Worker용)
│   ├── HealthCheck.cs
│   ├── TimerTrigger.cs
│   ├── Program.cs
│   ├── FunctionApp2.csproj
│   └── host.json
│
└── devops/
    ├── infra/                  # Bicep IaC 파일들
    │   ├── main.bicep          # 메인 템플릿
    │   ├── main.dev.bicepparam # Dev 환경 파라미터
    │   ├── main.staging.bicepparam
    │   ├── main.prod.bicepparam
    │   └── modules/            # Bicep 모듈들
    │       ├── storageAccount.bicep
    │       ├── appServicePlan.bicep
    │       ├── webApp.bicep
    │       ├── functionApp.bicep
    │       └── applicationInsights.bicep
    │
    └── deploy/                 # Azure Pipeline YAML
        ├── azure-pipelines-infra.yaml      # 인프라 배포
        ├── azure-pipelines-webapp.yaml     # Web App 배포
        └── azure-pipelines-functionapp.yaml # Function App 배포
```

## 배포되는 Azure 리소스

| 리소스 | 용도 |
|--------|------|
| Storage Account | Function App 스토리지, Blob 저장소 |
| App Service Plan | Web App, Function App 호스팅 |
| Application Insights | 모니터링 및 로깅 |
| Web App | React 프론트엔드 |
| Function App 1 | 백엔드 API |
| Function App 2 | 백그라운드 Worker |

## 환경변수 설정 방법

### 1. Bicep 파라미터 파일에서 설정

`devops/infra/main.dev.bicepparam` 예시:
```bicep
// Web App 환경변수
param webAppAdditionalSettings = {
  REACT_APP_GA_TRACKING_ID: 'UA-XXXXXXXX-X'
  REACT_APP_FEATURE_FLAG_NEW_UI: 'true'
}

// Function App 환경변수
param functionApp1AdditionalSettings = {
  DEBUG_MODE: 'true'
  LOG_LEVEL: 'Debug'
}
```

### 2. 민감한 정보는 Azure DevOps 변수 그룹 사용

Azure DevOps > Library > Variable Groups에서 설정:
- `dev-variables`
- `staging-variables`
- `prod-variables`

파이프라인에서 참조:
```yaml
variables:
  - group: dev-variables  # SERVICEBUS_CONNECTION_STRING 등
```

## 로컬 개발 환경

### Web App
```bash
cd web-app
npm install
npm start
```

### Function App
```bash
cd function-app-1
dotnet restore
func start
```

## Azure DevOps 설정

### 1. Service Connection 생성
- Project Settings > Service connections > New > Azure Resource Manager
- 이름: `Azure-Service-Connection`

### 2. Agent Pool 설정
- Project Settings > Agent pools > Add pool
- 이름: `Self-Hosted-Linux`
- Self-hosted Linux agent 등록

### 3. Variable Groups 생성
- Pipelines > Library > + Variable group
- 환경별로 생성 (dev-variables, staging-variables, prod-variables)

### 4. Environments 설정 (승인 게이트)
- Pipelines > Environments
- `production` 환경에 Approvals 설정

## 파이프라인 등록

1. Pipelines > New pipeline
2. Azure Repos Git 선택
3. Existing Azure Pipelines YAML file 선택
4. 경로 선택:
   - `/devops/deploy/azure-pipelines-infra.yaml`
   - `/devops/deploy/azure-pipelines-webapp.yaml`
   - `/devops/deploy/azure-pipelines-functionapp.yaml`

## 배포 플로우

```
develop 브랜치 push
    ↓
[Build] → [Deploy Dev] → [Deploy Staging]

main 브랜치 push
    ↓
[Build] → [승인] → [Deploy Production]
```

## 명령어 참고

### Bicep 로컬 배포
```bash
# 검증
az bicep build --file devops/infra/main.bicep

# What-If 분석
az deployment group what-if \
  --resource-group rg-myproject-dev \
  --template-file devops/infra/main.bicep \
  --parameters devops/infra/main.dev.bicepparam

# 실제 배포
az deployment group create \
  --resource-group rg-myproject-dev \
  --template-file devops/infra/main.bicep \
  --parameters devops/infra/main.dev.bicepparam
```
