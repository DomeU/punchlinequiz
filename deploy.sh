#!/bin/bash

# Punchline Quiz - Supabase Deployment Script

echo "=== Punchline Quiz Supabase Setup ==="

# Create .env if it doesn't exist
if [ ! -f .env ]; then
    echo "Creating .env file..."
    cat > .env << 'ENVEOF'
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
ENVEOF
    
    echo "⚠️  Edit .env and replace with YOUR credentials!"
fi

# Check Supabase connection test
echo "Testing Supabase connection..."
curl -s https://your-project-id.supabase.co/health || \
    echo "Note: Connection test may fail if using local dev without backend"

echo ""
echo "=== Next Steps ==="
echo "1. Copy .env to your Supabase project dashboard"
echo "2. Run migration: sql/migrate_questions.sql in SQL Editor"
echo "3. Seed questions with: sql/init_questions.sql"
echo "4. Test at http://localhost:8000"
echo ""
echo "See SUPABASE_SETUP.md for detailed instructions."
