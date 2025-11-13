#!/bin/bash

# Stop all local development services

echo "🛑 Stopping local development services..."
echo ""

# Stop Docker containers
if docker-compose ps | grep -q "Up"; then
    echo "Stopping Docker containers..."
    docker-compose down
    echo "✅ Docker containers stopped"
else
    echo "ℹ️  No running Docker containers found"
fi

echo ""
echo "✅ All services stopped"
echo ""
echo "💡 To clean up all data (including database volumes), run:"
echo "   docker-compose down -v"
echo ""
