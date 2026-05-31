async function testAPI() {
  console.log("1. Test Register");
  const registerRes = await fetch("http://127.0.0.1:3000/api/auth/register", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email: "user@example.com", password: "password123" })
  });
  const registerData = await registerRes.json();
  console.log("Register response:", registerData);

  console.log("\n2. Test Login");
  const loginRes = await fetch("http://127.0.0.1:3000/api/auth/login", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ email: "user@example.com", password: "password123" })
  });
  const loginData = await loginRes.json();
  console.log("Login response:", loginData);

  if (loginData.token) {
    console.log("\n3. Test Protected Route (/me)");
    const meRes = await fetch("http://127.0.0.1:3000/api/auth/me", {
      headers: { "Authorization": "Bearer " + loginData.token }
    });
    console.log("Me response:", await meRes.json());
    
    console.log("\n4. Test Admin Route (should fail with READ_ONLY)");
    const adminRes = await fetch("http://localhost:3000/api/auth/admin-only", {
      headers: { "Authorization": "Bearer " + loginData.token }
    });
    console.log("Admin response:", await adminRes.json());
  }
}

testAPI().catch(console.error);
