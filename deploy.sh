#!/bin/bash

# ISMT College Azure Deployment Script
# This script deploys the ISMT College website to Azure

set -e

# Default values
RESOURCE_GROUP_NAME=""
LOCATION="East US"
WEB_APP_NAME="ismtcollege-webapp"
POSTGRESQL_SERVER_NAME="ismtcollege-db"
DATABASE_NAME="ismtcollege"
ADMIN_USERNAME="dbadmin"
ADMIN_PASSWORD="SecurePassword123!"

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -g|--resource-group)
            RESOURCE_GROUP_NAME="$2"
            shift 2
            ;;
        -l|--location)
            LOCATION="$2"
            shift 2
            ;;
        -w|--webapp-name)
            WEB_APP_NAME="$2"
            shift 2
            ;;
        -p|--postgresql-server)
            POSTGRESQL_SERVER_NAME="$2"
            shift 2
            ;;
        -d|--database-name)
            DATABASE_NAME="$2"
            shift 2
            ;;
        -u|--admin-username)
            ADMIN_USERNAME="$2"
            shift 2
            ;;
        -p|--admin-password)
            ADMIN_PASSWORD="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 -g RESOURCE_GROUP_NAME [OPTIONS]"
            echo "Options:"
            echo "  -g, --resource-group     Resource group name (required)"
            echo "  -l, --location          Azure location (default: East US)"
            echo "  -w, --webapp-name       Web app name (default: ismtcollege-webapp)"
            echo "  -p, --postgresql-server PostgreSQL server name (default: ismtcollege-db)"
            echo "  -d, --database-name     Database name (default: ismtcollege)"
            echo "  -u, --admin-username    Database admin username (default: dbadmin)"
            echo "  -p, --admin-password    Database admin password (default: SecurePassword123!)"
            echo "  -h, --help              Show this help message"
            exit 0
            ;;
        *)
            echo "Unknown option $1"
            exit 1
            ;;
    esac
done

# Check if resource group name is provided
if [ -z "$RESOURCE_GROUP_NAME" ]; then
    echo "Error: Resource group name is required. Use -g or --resource-group option."
    exit 1
fi

echo "Starting ISMT College Azure Deployment..." | grep -E ".*" --color=always

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo "Error: Azure CLI is not installed. Please install it from https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
fi

# Check if user is logged in
if ! az account show &> /dev/null; then
    echo "Please log in to Azure CLI first:"
    az login
fi

# Create resource group
echo "Creating resource group: $RESOURCE_GROUP_NAME" | grep -E ".*" --color=always
az group create --name "$RESOURCE_GROUP_NAME" --location "$LOCATION"

# Deploy Azure resources using ARM template
echo "Deploying Azure resources..." | grep -E ".*" --color=always
az deployment group create \
    --resource-group "$RESOURCE_GROUP_NAME" \
    --template-file azure-deploy.json \
    --parameters azure-deploy.parameters.json \
    --parameters webAppName="$WEB_APP_NAME" \
    --parameters postgresqlServerName="$POSTGRESQL_SERVER_NAME" \
    --parameters databaseName="$DATABASE_NAME" \
    --parameters administratorLogin="$ADMIN_USERNAME" \
    --parameters administratorLoginPassword="$ADMIN_PASSWORD" \
    --parameters location="$LOCATION"

# Build and publish the application
echo "Building and publishing the application..." | grep -E ".*" --color=always
dotnet publish -c Release -o ./publish

# Create deployment package
echo "Creating deployment package..." | grep -E ".*" --color=always
cd publish
zip -r ../ISMTCollege.zip .
cd ..

# Deploy to Azure App Service
echo "Deploying to Azure App Service..." | grep -E ".*" --color=always
az webapp deployment source config-zip \
    --resource-group "$RESOURCE_GROUP_NAME" \
    --name "$WEB_APP_NAME" \
    --src "./ISMTCollege.zip"

# Run database migrations
echo "Running database migrations..." | grep -E ".*" --color=always
CONNECTION_STRING="Host=$POSTGRESQL_SERVER_NAME.postgres.database.azure.com;Database=$DATABASE_NAME;Username=$ADMIN_USERNAME;Password=$ADMIN_PASSWORD;SSL Mode=Require"
az webapp config appsettings set --resource-group "$RESOURCE_GROUP_NAME" --name "$WEB_APP_NAME" --settings "DefaultConnection=$CONNECTION_STRING"

# Get the web app URL
WEB_APP_URL=$(az webapp show --resource-group "$RESOURCE_GROUP_NAME" --name "$WEB_APP_NAME" --query "defaultHostName" -o tsv)
FULL_URL="https://$WEB_APP_URL"

echo "Deployment completed successfully!" | grep -E ".*" --color=always
echo "Web App URL: $FULL_URL" | grep -E ".*" --color=always
echo "Resource Group: $RESOURCE_GROUP_NAME" | grep -E ".*" --color=always
echo "PostgreSQL Server: $POSTGRESQL_SERVER_NAME.postgres.database.azure.com" | grep -E ".*" --color=always

# Clean up local files
rm -rf ./publish
rm -f ./ISMTCollege.zip

echo "Local cleanup completed." | grep -E ".*" --color=always

