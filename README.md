# ISMT College Website

A modern, responsive college website built with ASP.NET Core MVC (.NET 6) and PostgreSQL, designed for cloud deployment on Azure.

## Features

- **Responsive Design**: Modern, mobile-friendly interface
- **Contact Form**: Functional contact form with database storage
- **Navigation**: Clean navigation with Home, About, Courses, and Contact pages
- **Database Integration**: PostgreSQL with Entity Framework Core
- **Cloud Ready**: Configured for Azure App Service deployment

## Technology Stack

- **Backend**: ASP.NET Core MVC (.NET 6)
- **Database**: PostgreSQL
- **ORM**: Entity Framework Core
- **Frontend**: Bootstrap 5, HTML5, CSS3, JavaScript
- **Cloud Platform**: Azure (App Service + PostgreSQL Flexible Server)

## Prerequisites

- .NET 6 SDK
- PostgreSQL (local or cloud)
- Visual Studio 2022 or VS Code (optional)

## Local Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ISMTCollege
   ```

2. **Install dependencies**
   ```bash
   dotnet restore
   ```

3. **Configure database connection**
   - Update `appsettings.json` with your PostgreSQL connection string:
   ```json
   {
     "ConnectionStrings": {
       "DefaultConnection": "Host=localhost;Database=ismtcollege;Username=postgres;Password=your_password"
     }
   }
   ```

4. **Run database migrations**
   ```bash
   dotnet ef database update
   ```

5. **Run the application**
   ```bash
   dotnet run
   ```

6. **Access the application**
   - Navigate to `https://localhost:7001` or `http://localhost:5000`

## Database Schema

### Contacts Table
- `Id` (Primary Key, Auto-increment)
- `Name` (Required, Max 100 characters)
- `Email` (Required, Valid email format, Max 255 characters)
- `Message` (Required, Max 1000 characters)
- `CreatedAt` (Timestamp, Auto-generated)

## Azure Deployment

### Prerequisites
- Azure subscription
- Azure CLI installed
- PostgreSQL Flexible Server created

### Deployment Steps

1. **Create Azure App Service**
   ```bash
   az webapp create --resource-group myResourceGroup --plan myAppServicePlan --name ismtcollege-webapp --runtime "DOTNET|6.0"
   ```

2. **Configure connection string**
   ```bash
   az webapp config connection-string set --resource-group myResourceGroup --name ismtcollege-webapp --connection-string-type PostgreSQL --settings DefaultConnection="Host=your-server.postgres.database.azure.com;Database=ismtcollege;Username=your-username;Password=your-password;SSL Mode=Require"
   ```

3. **Deploy the application**
   ```bash
   dotnet publish -c Release
   az webapp deployment source config-zip --resource-group myResourceGroup --name ismtcollege-webapp --src ./bin/Release/net6.0/publish/ISMTCollege.zip
   ```

## Project Structure

```
ISMTCollege/
├── Controllers/
│   └── HomeController.cs
├── Data/
│   └── ApplicationDbContext.cs
├── Migrations/
│   ├── 20241201000000_InitialCreate.cs
│   └── ApplicationDbContextModelSnapshot.cs
├── Models/
│   └── Contact.cs
├── Views/
│   ├── Home/
│   │   ├── Index.cshtml
│   │   ├── About.cshtml
│   │   ├── Courses.cshtml
│   │   └── Contact.cshtml
│   └── Shared/
│       ├── _Layout.cshtml
│       ├── _ViewImports.cshtml
│       └── _ViewStart.cshtml
├── wwwroot/
│   ├── css/
│   │   └── site.css
│   └── js/
│       └── site.js
├── appsettings.json
├── appsettings.Development.json
├── Program.cs
└── ISMTCollege.csproj
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For support and questions, please contact the development team or create an issue in the repository.

