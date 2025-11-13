#!/bin/bash

# Quick Start Script for Local Development
# This script helps you start all necessary services for local development

set -e

echo "🚀 SierraLab API Manager - Local Development Setup"
echo "=================================================="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

# Check if docker-compose.yml exists
if [ ! -f "docker-compose.yml" ]; then
    echo "❌ docker-compose.yml not found. Are you in the project root?"
    exit 1
fi

echo "Step 1: Starting databases (PostgreSQL & DynamoDB)..."
docker-compose up -d

echo ""
echo "Waiting for databases to be ready..."
sleep 5

echo ""
echo "Step 2: Initializing DynamoDB tables..."
if [ -f "scripts/init-dynamodb-local.sh" ]; then
    ./scripts/init-dynamodb-local.sh
else
    echo "⚠️  init-dynamodb-local.sh not found. Skipping DynamoDB initialization."
fi

echo ""
echo "Step 3: Checking backend setup..."
if [ ! -f "backend/.env" ]; then
    echo "📝 Creating backend/.env from .env.example..."
    if [ -f "backend/.env.example" ]; then
        cp backend/.env.example backend/.env
        echo "✅ Created backend/.env"
    else
        echo "⚠️  backend/.env.example not found"
    fi
else
    echo "✅ backend/.env already exists"
fi

if [ ! -d "backend/venv" ]; then
    echo "📦 Creating Python virtual environment..."
    cd backend
    python3 -m venv venv
    cd ..
    echo "✅ Virtual environment created"
else
    echo "✅ Virtual environment already exists"
fi

echo ""
echo "Step 4: Checking frontend setup..."
if [ ! -f "frontend/.env.local" ]; then
    echo "📝 Creating frontend/.env.local from .env.local.example..."
    if [ -f "frontend/.env.local.example" ]; then
        cp frontend/.env.local.example frontend/.env.local
        echo "✅ Created frontend/.env.local"
    else
        echo "⚠️  frontend/.env.local.example not found"
    fi
else
    echo "✅ frontend/.env.local already exists"
fi

# Check if node_modules exists
if [ ! -d "frontend/node_modules" ]; then
    echo "📦 Installing frontend dependencies..."
    echo "⏳ This may take a few minutes..."
    cd frontend
    npm install --silent
    cd ..
    echo "✅ Frontend dependencies installed"
else
    echo "✅ Frontend dependencies already installed"
fi

# Setup auth.local.js for local development
if [ -f "frontend/src/store/auth.local.js" ]; then
    echo ""
    echo "📝 Setting up local authentication..."
    cd frontend/src/store
    if [ ! -f "auth.cognito.js" ]; then
        cp auth.js auth.cognito.js
        echo "✅ Backed up auth.js to auth.cognito.js"
    fi
    cp auth.local.js auth.js
    echo "✅ Configured local authentication (no Cognito required)"
    cd ../../..
fi

echo ""
echo "=================================================="
echo "✨ Setup complete! Your environment is ready."
echo "=================================================="
echo ""
echo "📊 Database Admin UIs:"
echo "   - DynamoDB Admin: http://localhost:8001"
echo "   - PostgreSQL: localhost:5432 (user: postgres, pass: postgres)"
echo ""
echo "🚀 To start the application:"
echo ""
echo "   Terminal 1 - Backend:"
echo "   $ cd backend"
echo "   $ source venv/bin/activate"
echo "   $ python src/main.py"
echo ""
echo "   Terminal 2 - Frontend:"
echo "   $ cd frontend"
echo "   $ npm run dev"
echo ""
echo "🌐 After starting:"
echo "   - Backend API: http://localhost:8000"
echo "   - API Docs: http://localhost:8000/docs"
echo "   - Frontend: http://localhost:5173"
echo ""
echo "🔑 Login credentials (local dev):"
echo "   - Email: any email address"
echo "   - Password: any password"
echo ""
echo "💡 Tip: Run './scripts/stop-local.sh' to stop all services"
echo ""
