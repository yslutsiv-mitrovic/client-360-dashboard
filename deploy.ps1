#!/usr/bin/env powershell
# ============================================================================
# NEW TRIAL 360 — Web Resource Deployment Script
# Deploys the Client 360 HTML web resource to Dynamics 365
# ============================================================================

$ErrorActionPreference = "Stop"
$SrcDir = Join-Path $PSScriptRoot "src\webresources"
$SolutionName = "NewTrial360"
$PublisherPrefix = "new"

# Web resource definitions
$WebResources = @(
    @{
        Name        = "${PublisherPrefix}_/newtrial360/client360.html"
        DisplayName = "New Trial 360 - Client 360 Dashboard"
        Type        = 1   # HTML
        File        = "client360.html"
    }
)

Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  NEW TRIAL 360 — Web Resource Deployment" -ForegroundColor Cyan
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host ""

# ---- Step 1: Verify PAC CLI connection ----
Write-Host "[1/4] Verifying PAC CLI connection..." -ForegroundColor Yellow
try {
    $authList = pac auth list 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Error "PAC CLI not authenticated. Run: pac auth create --environment <your-org-url>"
        exit 1
    }
    Write-Host "  PAC CLI authenticated." -ForegroundColor Green
    Write-Host $authList
} catch {
    Write-Error "PAC CLI not found. Install: winget install Microsoft.PowerAppsCLI"
    exit 1
}

# ---- Step 2: Validate source files ----
Write-Host ""
Write-Host "[2/4] Validating source files..." -ForegroundColor Yellow
foreach ($wr in $WebResources) {
    $filePath = Join-Path $SrcDir $wr.File
    if (-not (Test-Path $filePath)) {
        Write-Error "File not found: $filePath"
        exit 1
    }
    $size = (Get-Item $filePath).Length
    Write-Host "  OK: $($wr.File) ($([math]::Round($size/1024, 1)) KB)" -ForegroundColor Green
}

# ---- Step 3: Get access token and upload ----
Write-Host ""
Write-Host "[3/4] Uploading web resources..." -ForegroundColor Yellow

# Get auth info
$authJson = pac auth list --json 2>$null | ConvertFrom-Json
$activeAuth = $authJson | Where-Object { $_.IsActive -eq $true } | Select-Object -First 1
if (-not $activeAuth) {
    $activeAuth = $authJson | Select-Object -First 1
}
$orgUrl = $activeAuth.EnvironmentUrl
if (-not $orgUrl) {
    Write-Error "Cannot determine org URL from active PAC auth profile."
    exit 1
}
Write-Host "  Target: $orgUrl" -ForegroundColor Cyan

# Get access token
$tokenResult = pac auth token --audience $orgUrl 2>&1
if ($tokenResult -match "token:\s*(.+)") {
    $token = $matches[1].Trim()
} else {
    # Fallback: try direct parsing
    $token = ($tokenResult | Select-String -Pattern "^[A-Za-z0-9\-_\.]+$" | Select-Object -First 1).ToString().Trim()
}

if (-not $token) {
    Write-Host "  Could not get token via pac auth token. Trying pac org who..." -ForegroundColor Yellow
    # Alternative: use pac solution commands directly
}

$headers = @{
    "Authorization"    = "Bearer $token"
    "Content-Type"     = "application/json"
    "OData-MaxVersion" = "4.0"
    "OData-Version"    = "4.0"
    "Accept"           = "application/json"
}

$apiBase = "$($orgUrl.TrimEnd('/'))}/api/data/v9.2"

foreach ($wr in $WebResources) {
    $filePath = Join-Path $SrcDir $wr.File
    $content = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($filePath))

    Write-Host "  Uploading: $($wr.DisplayName)..." -ForegroundColor Yellow

    # Check if web resource already exists
    $filter = "name eq '$($wr.Name)'"
    $existUrl = "$apiBase/webresourceset?`$filter=$filter&`$select=webresourceid"
    try {
        $existing = Invoke-RestMethod -Uri $existUrl -Headers $headers -Method Get
    } catch {
        Write-Warning "  Could not check existing web resource: $_"
    }

    $body = @{
        name            = $wr.Name
        displayname     = $wr.DisplayName
        webresourcetype = $wr.Type
        content         = $content
    } | ConvertTo-Json -Depth 3

    if ($existing.value.Count -gt 0) {
        # Update existing
        $wrId = $existing.value[0].webresourceid
        $updateUrl = "$apiBase/webresourceset($wrId)"
        try {
            Invoke-RestMethod -Uri $updateUrl -Headers $headers -Method Patch -Body $body
            Write-Host "  UPDATED: $($wr.Name) [$wrId]" -ForegroundColor Green
        } catch {
            Write-Error "  Failed to update $($wr.Name): $_"
        }
    } else {
        # Create new
        try {
            $result = Invoke-RestMethod -Uri "$apiBase/webresourceset" -Headers $headers -Method Post -Body $body
            Write-Host "  CREATED: $($wr.Name)" -ForegroundColor Green
        } catch {
            Write-Error "  Failed to create $($wr.Name): $_"
        }
    }
}

# ---- Step 4: Publish ----
Write-Host ""
Write-Host "[4/4] Publishing customizations..." -ForegroundColor Yellow
try {
    $publishBody = @{
        ParameterXml = "<importexportxml><webresources><webresource>{0}</webresource></webresources></importexportxml>" -f ($WebResources | ForEach-Object { $_.Name })
    } | ConvertTo-Json

    Invoke-RestMethod -Uri "$apiBase/PublishAllXml" -Headers $headers -Method Post
    Write-Host "  Published!" -ForegroundColor Green
} catch {
    Write-Warning "  Auto-publish failed. Publish manually from Dynamics 365."
}

Write-Host ""
Write-Host "================================================================" -ForegroundColor Green
Write-Host "  Deployment complete!" -ForegroundColor Green
Write-Host "  Web resource: $($WebResources[0].Name)" -ForegroundColor Cyan
Write-Host ""
Write-Host "  To embed in a Contact form:" -ForegroundColor White
Write-Host "  1. Open Power Apps > Contact form editor" -ForegroundColor White
Write-Host "  2. Add a Web Resource control to a tab/section" -ForegroundColor White
Write-Host "  3. Select: $($WebResources[0].Name)" -ForegroundColor White
Write-Host "  4. Set 'Pass record object-type code and unique identifier'" -ForegroundColor White
Write-Host "     as query string parameters = YES" -ForegroundColor White
Write-Host "  5. Save and Publish the form" -ForegroundColor White
Write-Host "================================================================" -ForegroundColor Green
