# ISMT College Azure Deployment Script
# This script deploys the ISMT College website to Azure

param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroupName,
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "East US",
    
    [Parameter(Mandatory=$false)]
    [string]$WebAppName = "ismtcollege-webapp",
    
    [Parameter(Mandatory=$false)]
    [string]$PostgreSQLServerName = "ismtcollege-db",
    
    [Parameter(Mandatory=$false)]
    [string]$DatabaseName = "ismtcollege",
    
    [Parameter(Mandatory=$false)]
    [string]$AdminUsername = "dbadmin",
    
    [Parameter(Mandatory=$false)]
    [string]$AdminPassword = "SecurePassword123!"
)

Write-Host "Starting ISMT College Azure Deployment..." -ForegroundColor Green

# Check if Azure CLI is installed
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Write-Error "Azure CLI is not installed. Please install it from https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
}

# Check if user is logged in
$account = az account show 2>$null
if (-not $account) {
    Write-Host "Please log in to Azure CLI first:" -ForegroundColor Yellow
    az login
}

# Create resource group
Write-Host "Creating resource group: $ResourceGroupName" -ForegroundColor Yellow
az group create --name $ResourceGroupName --location $Location

if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to create resource group"
    exit 1
}

# Deploy Azure resources using ARM template
Write-Host "Deploying Azure resources..." -ForegroundColor Yellow
az deployment group create `
    --resource-group $ResourceGroupName `
    --template-file azure-deploy.json `
    --parameters azure-deploy.parameters.json `
    --parameters webAppName=$WebAppName `
    --parameters postgresqlServerName=$PostgreSQLServerName `
    --parameters databaseName=$DatabaseName `
    --parameters administratorLogin=$AdminUsername `
    --parameters administratorLoginPassword=$AdminPassword `
    --parameters location=$Location

if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to deploy Azure resources"
    exit 1
}

# Build and publish the application
Write-Host "Building and publishing the application..." -ForegroundColor Yellow
dotnet publish -c Release -o ./publish

if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to build the application"
    exit 1
}

# Create deployment package
Write-Host "Creating deployment package..." -ForegroundColor Yellow
Compress-Archive -Path "./publish/*" -DestinationPath "./ISMTCollege.zip" -Force

# Deploy to Azure App Service
Write-Host "Deploying to Azure App Service..." -ForegroundColor Yellow
az webapp deployment source config-zip `
    --resource-group $ResourceGroupName `
    --name $WebAppName `
    --src "./ISMTCollege.zip"

if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to deploy to Azure App Service"
    exit 1
}

# Run database migrations
Write-Host "Running database migrations..." -ForegroundColor Yellow
$connectionString = "Host=$PostgreSQLServerName.postgres.database.azure.com;Database=$DatabaseName;Username=$AdminUsername;Password=$AdminPassword;SSL Mode=Require"
az webapp config appsettings set --resource-group $ResourceGroupName --name $WebAppName --settings "DefaultConnection=$connectionString"

# Get the web app URL
$webAppUrl = az webapp show --resource-group $ResourceGroupName --name $WebAppName --query "defaultHostName" -o tsv
$fullUrl = "https://$webAppUrl"

Write-Host "Deployment completed successfully!" -ForegroundColor Green
Write-Host "Web App URL: $fullUrl" -ForegroundColor Cyan
Write-Host "Resource Group: $ResourceGroupName" -ForegroundColor Cyan
Write-Host "PostgreSQL Server: $PostgreSQLServerName.postgres.database.azure.com" -ForegroundColor Cyan

# Clean up local files
Remove-Item -Path "./publish" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "./ISMTCollege.zip" -Force -ErrorAction SilentlyContinue

Write-Host "Local cleanup completed." -ForegroundColor Green

