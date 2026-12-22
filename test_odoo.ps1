# GBSERP - Odoo test for the office server. Run from the project folder:
#   powershell -ExecutionPolicy Bypass -File .\test_odoo.ps1
# It finds the database, checks the API key, finds your login, checks your password,
# and writes odoo.json. Delete this file after testing: it holds the API key.

$server = "http://192.168.1.115:8060"
$key = "21fa6cff4cde28f0985e25b4ce3128feb5a99400"

Write-Host ""
Write-Host "=== 1. Database on $server ===" -ForegroundColor Cyan
$db = ""
try {
  $list = Invoke-RestMethod -Method Post -Uri "$server/web/database/list" -ContentType "application/json" -Body '{"jsonrpc":"2.0","method":"call","params":{}}'
  $names = @($list.result)
  Write-Host "Databases: $($names -join ', ')"
  if ($names.Count -eq 1) { $db = $names[0] } else { $db = Read-Host "Which one do you use in the browser" }
} catch {
  Write-Host "Could not list databases -> $($_.Exception.Message)" -ForegroundColor Yellow
  $db = Read-Host "Database name (Odoo admin knows it)"
}
Write-Host "Using database: $db" -ForegroundColor Green

Write-Host ""
Write-Host "=== 2. API key ===" -ForegroundColor Cyan
$headers = @{ "Authorization" = "bearer $key"; "X-Odoo-Database" = $db }
$login = $null
try {
  $ctx = Invoke-RestMethod -Method Post -Uri "$server/json/2/res.users/context_get" -Headers $headers -ContentType "application/json" -Body "{}"
  $me = Invoke-RestMethod -Method Post -Uri "$server/json/2/res.users/read" -Headers $headers -ContentType "application/json" `
    -Body (@{ ids = @($ctx.uid); fields = @("name", "login") } | ConvertTo-Json)
  $login = $me[0].login
  Write-Host "KEY OK -> belongs to $($me[0].name), LOGIN = $login" -ForegroundColor Green
} catch {
  Write-Host "KEY NOT accepted -> $($_.Exception.Message)" -ForegroundColor Red
}

@{ ODOO_URL = $server; ODOO_DB = $db; ODOO_API_KEY = $key } | ConvertTo-Json | Set-Content odoo.json -Encoding ascii
Write-Host "odoo.json written (ODOO_URL, ODOO_DB, ODOO_API_KEY)." -ForegroundColor Green

Write-Host ""
Write-Host "=== 3. App login ===" -ForegroundColor Cyan
if (-not $login) { $login = Read-Host "Odoo login (as you type it in the browser)" }
Write-Host "Login: $login"
$password = Read-Host "Odoo password (it will show while typing)"
$body = @{ jsonrpc = "2.0"; method = "call"; params = @{ db = $db; login = $login; password = $password } } | ConvertTo-Json -Depth 5
try {
  $r = Invoke-RestMethod -Method Post -Uri "$server/web/session/authenticate" -ContentType "application/json" -Body $body
  if ($r.result.uid) {
    Write-Host "LOGIN OK -> in the app:  login $login  +  this password" -ForegroundColor Green
  } else {
    Write-Host "LOGIN FAILED -> $($r.error.data.message) (login or password wrong)" -ForegroundColor Red
  }
} catch { Write-Host "Could not reach the server -> $($_.Exception.Message)" -ForegroundColor Red }
