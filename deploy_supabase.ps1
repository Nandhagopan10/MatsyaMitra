# Supabase Deployment Script
# This script deploys your database schema to Supabase

Write-Host "🚀 MatsyaMitra Supabase Deployment Script" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$SUPABASE_URL = "https://pdtmukcdndsbzxlwhxcy.supabase.co"
$SUPABASE_DB_PASSWORD = "nandhan@2004"
$MIGRATION_FILE = "supabase/migrations/001_initial_schema.sql"

# Check if migration file exists
if (-Not (Test-Path $MIGRATION_FILE)) {
    Write-Host "❌ Error: Migration file not found at $MIGRATION_FILE" -ForegroundColor Red
    exit 1
}

Write-Host "📋 Deployment Configuration:" -ForegroundColor Yellow
Write-Host "   Project URL: $SUPABASE_URL" -ForegroundColor White
Write-Host "   Migration: $MIGRATION_FILE" -ForegroundColor White
Write-Host ""

# Extract project reference from URL
$PROJECT_REF = "pdtmukcdndsbzxlwhxcy"
$DB_HOST = "db.$PROJECT_REF.supabase.co"
$DB_PORT = "5432"
$DB_NAME = "postgres"
$DB_USER = "postgres"

Write-Host "🔌 Connecting to Supabase database..." -ForegroundColor Yellow

# Use psql to execute the migration
# Note: You need PostgreSQL client (psql) installed
$env:PGPASSWORD = $SUPABASE_DB_PASSWORD

Write-Host "📦 Deploying database schema..." -ForegroundColor Yellow

try {
    # Execute the SQL migration file
    psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -f $MIGRATION_FILE
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "✅ Database schema deployed successfully!" -ForegroundColor Green
        Write-Host ""
        Write-Host "📊 Created tables:" -ForegroundColor Cyan
        Write-Host "   • users" -ForegroundColor White
        Write-Host "   • zones" -ForegroundColor White
        Write-Host "   • predictions" -ForegroundColor White
        Write-Host "   • catch_logs" -ForegroundColor White
        Write-Host "   • feedback" -ForegroundColor White
        Write-Host ""
        Write-Host "🔒 Row Level Security (RLS) policies enabled" -ForegroundColor Cyan
        Write-Host "🔧 Triggers and functions created" -ForegroundColor Cyan
        Write-Host ""
    } else {
        Write-Host "❌ Deployment failed. Check the error messages above." -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Error during deployment: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "💡 Make sure PostgreSQL client (psql) is installed:" -ForegroundColor Yellow
    Write-Host "   Download from: https://www.postgresql.org/download/windows/" -ForegroundColor White
    exit 1
}

# Clean up
Remove-Item Env:\PGPASSWORD

Write-Host "🎉 Deployment complete!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Verify tables in Supabase Dashboard: https://supabase.com/dashboard/project/$PROJECT_REF/editor" -ForegroundColor White
Write-Host "2. Run your Flutter app: flutter run" -ForegroundColor White
Write-Host "3. Check the DEPLOYMENT_GUIDE.md for more information" -ForegroundColor White
