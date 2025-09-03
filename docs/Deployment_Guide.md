# ISMT College Website Deployment Guide

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Local Development Setup](#local-development-setup)
3. [Azure Deployment](#azure-deployment)
4. [Database Setup](#database-setup)
5. [Configuration](#configuration)
6. [Testing](#testing)
7. [Troubleshooting](#troubleshooting)

## Prerequisites

### Software Requirements
- .NET 6 SDK
- PostgreSQL (for local development)
- Azure CLI (for cloud deployment)
- Git (for version control)
- Visual Studio 2022 or VS Code (optional)

### Azure Requirements
- Azure subscription
- Contributor access to Azure resources
- Azure CLI installed and configured

## Local Development Setup

### 1. Clone the Repository
```bash
git clone <repository-url>
cd ISMTCollege
```

### 2. Install Dependencies
```bash
dotnet restore
```

### 3. Configure Local Database

#### Install PostgreSQL
- **Windows**: Download from https://www.postgresql.org/download/windows/
- **macOS**: `brew install postgresql`
- **Linux**: `sudo apt-get install postgresql postgresql-contrib`

#### Create Database
```sql
-- Connect to PostgreSQL as superuser
psql -U postgres

-- Create database
CREATE DATABASE ismtcollege_dev;

-- Create user (optional)
CREATE USER ismtcollege_user WITH PASSWORD 'your_password';
GRANT ALL PRIVILEGES ON DATABASE ismtcollege_dev TO ismtcollege_user;
```

### 4. Update Connection String
Edit `appsettings.Development.json`:
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=localhost;Database=ismtcollege_dev;Username=postgres;Password=your_password"
  }
}
```

### 5. Run Database Migrations
```bash
dotnet ef database update
```

### 6. Run the Application
```bash
dotnet run
```

The application will be available at:
- HTTPS: `https://localhost:7001`
- HTTP: `http://localhost:5000`

## Azure Deployment

### Method 1: Automated Deployment Script

#### PowerShell (Windows)
```powershell
# Make script executable
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Run deployment
.\deploy.ps1 -ResourceGroupName "ISMTCollege-RG"
```

#### Bash (Linux/macOS)
```bash
# Make script executable
chmod +x deploy.sh

# Run deployment
./deploy.sh -g ISMTCollege-RG
```

### Method 2: Manual Deployment

#### 1. Create Resource Group
```bash
az group create --name ISMTCollege-RG --location "East US"
```

#### 2. Deploy Infrastructure
```bash
az deployment group create \
    --resource-group ISMTCollege-RG \
    --template-file azure-deploy.json \
    --parameters azure-deploy.parameters.json
```

#### 3. Build and Deploy Application
```bash
# Build application
dotnet publish -c Release -o ./publish

# Create deployment package
cd publish
zip -r ../ISMTCollege.zip .
cd ..

# Deploy to Azure
az webapp deployment source config-zip \
    --resource-group ISMTCollege-RG \
    --name ismtcollege-webapp \
    --src "./ISMTCollege.zip"
```

### Method 3: Azure DevOps Pipeline

Create `azure-pipelines.yml`:
```yaml
trigger:
- main

pool:
  vmImage: 'ubuntu-latest'

variables:
  buildConfiguration: 'Release'
  azureSubscription: 'your-service-connection'
  resourceGroupName: 'ISMTCollege-RG'
  webAppName: 'ismtcollege-webapp'

stages:
- stage: Build
  displayName: 'Build and Test'
  jobs:
  - job: BuildJob
    displayName: 'Build Job'
    steps:
    - task: UseDotNet@2
      displayName: 'Use .NET 6'
      inputs:
        packageType: 'sdk'
        version: '6.0.x'
    
    - task: DotNetCoreCLI@2
      displayName: 'Restore packages'
      inputs:
        command: 'restore'
        projects: '**/*.csproj'
    
    - task: DotNetCoreCLI@2
      displayName: 'Build project'
      inputs:
        command: 'build'
        projects: '**/*.csproj'
        arguments: '--configuration $(buildConfiguration)'
    
    - task: DotNetCoreCLI@2
      displayName: 'Publish project'
      inputs:
        command: 'publish'
        projects: '**/*.csproj'
        arguments: '--configuration $(buildConfiguration) --output $(Build.ArtifactStagingDirectory)'
        zipAfterPublish: true

- stage: Deploy
  displayName: 'Deploy to Azure'
  dependsOn: Build
  condition: succeeded()
  jobs:
  - deployment: DeployJob
    displayName: 'Deploy Job'
    environment: 'production'
    strategy:
      runOnce:
        deploy:
          steps:
          - task: AzureWebApp@1
            displayName: 'Deploy to Azure Web App'
            inputs:
              azureSubscription: '$(azureSubscription)'
              appType: 'webApp'
              appName: '$(webAppName)'
              package: '$(Pipeline.Workspace)/drop/**/*.zip'
```

## Database Setup

### Azure PostgreSQL Flexible Server

#### 1. Create Server
```bash
az postgres flexible-server create \
    --resource-group ISMTCollege-RG \
    --name ismtcollege-db \
    --admin-user dbadmin \
    --admin-password "SecurePassword123!" \
    --sku-name Standard_B1ms \
    --tier Burstable \
    --public-access 0.0.0.0
```

#### 2. Create Database
```bash
az postgres flexible-server db create \
    --resource-group ISMTCollege-RG \
    --server-name ismtcollege-db \
    --database-name ismtcollege
```

#### 3. Configure Firewall Rules
```bash
# Allow Azure services
az postgres flexible-server firewall-rule create \
    --resource-group ISMTCollege-RG \
    --name ismtcollege-db \
    --rule-name AllowAzureServices \
    --start-ip-address 0.0.0.0 \
    --end-ip-address 0.0.0.0

# Allow your IP (replace with your actual IP)
az postgres flexible-server firewall-rule create \
    --resource-group ISMTCollege-RG \
    --name ismtcollege-db \
    --rule-name AllowMyIP \
    --start-ip-address YOUR_IP_ADDRESS \
    --end-ip-address YOUR_IP_ADDRESS
```

### Run Migrations on Azure

#### Option 1: Using Azure CLI
```bash
# Set connection string
az webapp config connection-string set \
    --resource-group ISMTCollege-RG \
    --name ismtcollege-webapp \
    --connection-string-type PostgreSQL \
    --settings DefaultConnection="Host=ismtcollege-db.postgres.database.azure.com;Database=ismtcollege;Username=dbadmin;Password=SecurePassword123!;SSL Mode=Require"

# Run migrations via Kudu console
az webapp ssh --resource-group ISMTCollege-RG --name ismtcollege-webapp
```

#### Option 2: Using Entity Framework CLI
```bash
# Set environment variable
export ConnectionStrings__DefaultConnection="Host=ismtcollege-db.postgres.database.azure.com;Database=ismtcollege;Username=dbadmin;Password=SecurePassword123!;SSL Mode=Require"

# Run migrations
dotnet ef database update
```

## Configuration

### Environment Variables

#### Development
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=localhost;Database=ismtcollege_dev;Username=postgres;Password=your_password"
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  }
}
```

#### Production (Azure)
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=ismtcollege-db.postgres.database.azure.com;Database=ismtcollege;Username=dbadmin;Password=SecurePassword123!;SSL Mode=Require"
  },
  "Logging": {
    "LogLevel": {
      "Default": "Warning",
      "Microsoft.AspNetCore": "Warning"
    }
  }
}
```

### Application Settings

#### Azure App Service Configuration
```bash
# Set application settings
az webapp config appsettings set \
    --resource-group ISMTCollege-RG \
    --name ismtcollege-webapp \
    --settings \
        ASPNETCORE_ENVIRONMENT=Production \
        WEBSITES_ENABLE_APP_SERVICE_STORAGE=false
```

## Testing

### Local Testing

#### 1. Unit Tests
```bash
dotnet test
```

#### 2. Integration Tests
```bash
dotnet test --filter Category=Integration
```

#### 3. Manual Testing
- Navigate to `https://localhost:7001`
- Test all navigation links
- Submit contact form
- Verify database entries

### Azure Testing

#### 1. Health Check
```bash
curl https://ismtcollege-webapp.azurewebsites.net/health
```

#### 2. Contact Form Test
```bash
curl -X POST https://ismtcollege-webapp.azurewebsites.net/Home/Contact \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "Name=Test User&Email=test@example.com&Message=Test message"
```

#### 3. Performance Testing
```bash
# Install Apache Bench
sudo apt-get install apache2-utils

# Run load test
ab -n 1000 -c 10 https://ismtcollege-webapp.azurewebsites.net/
```

## Troubleshooting

### Common Issues

#### 1. Database Connection Issues
**Error**: `Unable to connect to database`

**Solutions**:
- Verify connection string format
- Check firewall rules
- Ensure SSL is enabled
- Verify credentials

```bash
# Test connection
psql "Host=ismtcollege-db.postgres.database.azure.com;Database=ismtcollege;Username=dbadmin;Password=SecurePassword123!;SSL Mode=Require"
```

#### 2. Migration Issues
**Error**: `Migration failed`

**Solutions**:
- Check database permissions
- Verify connection string
- Run migrations manually

```bash
# Reset migrations
dotnet ef database drop
dotnet ef database update
```

#### 3. Deployment Issues
**Error**: `Deployment failed`

**Solutions**:
- Check Azure CLI login
- Verify resource group permissions
- Check application logs

```bash
# View application logs
az webapp log tail --resource-group ISMTCollege-RG --name ismtcollege-webapp
```

#### 4. Performance Issues
**Symptoms**: Slow page load times

**Solutions**:
- Enable Azure CDN
- Optimize database queries
- Implement caching
- Scale up App Service plan

### Monitoring and Logging

#### Application Insights
```bash
# Enable Application Insights
az monitor app-insights component create \
    --resource-group ISMTCollege-RG \
    --app ismtcollege-insights \
    --location "East US" \
    --kind web

# Connect to App Service
az webapp config appsettings set \
    --resource-group ISMTCollege-RG \
    --name ismtcollege-webapp \
    --settings APPINSIGHTS_INSTRUMENTATIONKEY="your-instrumentation-key"
```

#### Log Analytics
```bash
# Create Log Analytics workspace
az monitor log-analytics workspace create \
    --resource-group ISMTCollege-RG \
    --workspace-name ismtcollege-logs \
    --location "East US"
```

### Security Best Practices

#### 1. Connection String Security
- Use Azure Key Vault for sensitive data
- Enable managed identity
- Rotate passwords regularly

#### 2. Network Security
- Use private endpoints
- Configure network security groups
- Enable DDoS protection

#### 3. Application Security
- Enable HTTPS only
- Implement security headers
- Regular security updates

### Backup and Recovery

#### Database Backup
```bash
# Create manual backup
az postgres flexible-server backup create \
    --resource-group ISMTCollege-RG \
    --server-name ismtcollege-db \
    --backup-name manual-backup-$(date +%Y%m%d)
```

#### Application Backup
```bash
# Export application settings
az webapp config appsettings list \
    --resource-group ISMTCollege-RG \
    --name ismtcollege-webapp \
    --output table > app-settings-backup.txt
```

## Support and Maintenance

### Regular Maintenance Tasks

#### Weekly
- Review application logs
- Check performance metrics
- Verify backup status

#### Monthly
- Update dependencies
- Review security patches
- Performance optimization

#### Quarterly
- Disaster recovery testing
- Security audit
- Capacity planning

### Contact Information

For technical support:
- **Email**: support@ismtcollege.edu
- **Phone**: (555) 123-4567
- **Documentation**: [Internal Wiki](https://wiki.ismtcollege.edu)

---

**Last Updated**: December 2024  
**Version**: 1.0  
**Maintained by**: Azure Stream Pvt Ltd. Cloud Administration Team

