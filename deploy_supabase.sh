#!/bin/bash
# Supabase Deployment Script (Alternative using curl)
# This script deploys your database schema to Supabase using the REST API

echo "🚀 MatsyaMitra Supabase Deployment Script"
echo "=========================================="
echo ""

# Configuration
SUPABASE_URL="https://pdtmukcdndsbzxlwhxcy.supabase.co"
PROJECT_REF="pdtmukcdndsbzxlwhxcy"
MIGRATION_FILE="supabase/migrations/001_initial_schema.sql"

echo "📋 Deployment Configuration:"
echo "   Project URL: $SUPABASE_URL"
echo "   Migration: $MIGRATION_FILE"
echo ""

# Check if migration file exists
if [ ! -f "$MIGRATION_FILE" ]; then
    echo "❌ Error: Migration file not found at $MIGRATION_FILE"
    exit 1
fi

echo "⚠️  Note: For direct SQL deployment, you need either:"
echo "   1. Supabase CLI: npm install -g supabase"
echo "   2. PostgreSQL client (psql)"
echo "   3. Or use the Supabase Dashboard SQL Editor"
echo ""
echo "📝 To deploy manually:"
echo "   1. Go to: https://supabase.com/dashboard/project/$PROJECT_REF/sql/new"
echo "   2. Copy the contents of: $MIGRATION_FILE"
echo "   3. Paste and run in the SQL Editor"
echo ""
echo "✅ Alternatively, run the PowerShell script: ./deploy_supabase.ps1"
