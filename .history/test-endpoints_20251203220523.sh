#!/bin/bash

echo "🧪 Probando endpoints del backend..."
echo ""

# Test 1: Health Check
echo "1️⃣ Health Check:"
curl -s http://localhost:3000/health
echo -e "\n"

# Test 2: Dashboard Stats
echo "2️⃣ Dashboard Stats:"
curl -s http://localhost:3000/api/reports/dashboard
echo -e "\n"

echo "✅ Tests completados"
