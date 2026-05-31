#!/bin/bash
echo "Testing Register..."
curl -s -X POST -H 'Content-Type: application/json' -d '{"username":"testuser","password":"password123"}' http://localhost:3000/api/auth/register

echo -e "\n\nTesting Login..."
login_res=$(curl -s -X POST -H 'Content-Type: application/json' -d '{"username":"testuser","password":"password123"}' http://localhost:3000/api/auth/login)
echo $login_res

token=$(echo $login_res | grep -o '"token":"[^"]*' | grep -o '[^"]*$')

echo -e "\n\nTesting Protected Route /me..."
curl -s -X GET -H "Authorization: Bearer $token" http://localhost:3000/api/auth/me

echo -e "\n\nTesting Admin Route..."
curl -s -X GET -H "Authorization: Bearer $token" http://localhost:3000/api/auth/admin-only
