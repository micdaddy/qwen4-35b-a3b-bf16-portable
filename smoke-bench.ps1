param([string]$BaseUrl = "http://127.0.0.1:8080")
$ErrorActionPreference = "Stop"

Write-Host "[1/3] Checking $BaseUrl/health..." -ForegroundColor Cyan
$health = Invoke-RestMethod -Uri "$BaseUrl/health"
Write-Host "  Status: $($health.status)" -ForegroundColor Green

Write-Host "[2/3] Running text speed benchmark..." -ForegroundColor Cyan
$textBody = @{
  messages = @(@{ role = "user"; content = "Write a 5-line haiku sequence about local neural networks." })
  max_tokens = 128
  temperature = 0.2
} | ConvertTo-Json -Depth 4
$res = Invoke-RestMethod -Uri "$BaseUrl/v1/chat/completions" -Method Post -ContentType "application/json" -Body $textBody
$pp = [math]::Round($res.timings.prompt_per_second, 1)
$tg = [math]::Round($res.timings.predicted_per_second, 1)
Write-Host "  Prompt: $pp tok/s | Generation: $tg tok/s" -ForegroundColor Green

Write-Host "[3/3] Testing mmproj vision pipeline (1x1 PNG)..." -ForegroundColor Cyan
$pngB64 = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC"
$visBody = @{
  messages = @(@{
    role = "user"
    content = @(
      @{ type = "text"; text = "What color is this pixel? Reply in one word." },
      @{ type = "image_url"; image_url = @{ url = "data:image/png;base64,$pngB64" } }
    )
  })
  max_tokens = 16
} | ConvertTo-Json -Depth 6
$visRes = Invoke-RestMethod -Uri "$BaseUrl/v1/chat/completions" -Method Post -ContentType "application/json" -Body $visBody
Write-Host "  Vision reply: $($visRes.choices[0].message.content.Trim())" -ForegroundColor Green
