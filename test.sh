#!/bin/bash
echo -e "Testing Login to get Token..."
login_res=$(curl -s -X POST -H 'Content-Type: application/json' -d '{"username":"user_read","password":"321"}' http://localhost:3000/api/auth/login)
token=$(echo $login_res | grep -o '"token":"[^"]*' | grep -o '[^"]*$')

echo -e "\n\n1. Testing GET /api/assets WITHOUT Token (Should fail 401)..."
curl -i -s -X GET http://localhost:3000/api/assets

echo -e "\n\n2. Testing GET /api/assets WITH Token (Should return 3 assets)..."
curl -s -X GET -H "Authorization: Bearer $token" http://localhost:3000/api/assets

echo -e "\n\n3. Testing GET /api/assets/total-exposure WITH Token..."
curl -s -X GET -H "Authorization: Bearer $token" http://localhost:3000/api/assets/total-exposure
