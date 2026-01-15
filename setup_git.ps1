# ============================================
# Automated Git Setup Script for GitHub
# ============================================
# Script ini akan otomatis setup Git dan push ke GitHub
# Author: Antigravity AI Assistant
# ============================================

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "   Git Setup & GitHub Push Automation" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Cek apakah Git terinstall
Write-Host "Checking Git installation..." -ForegroundColor Yellow
try {
    $gitVersion = git --version
    Write-Host "[OK] Git found: $gitVersion" -ForegroundColor Green
}
catch {
    Write-Host "[ERROR] Git tidak terinstall!" -ForegroundColor Red
    Write-Host "   Download Git dari: https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Cek apakah sudah ada .git directory
if (Test-Path ".git") {
    Write-Host "[WARNING] Git repository sudah ada di folder ini!" -ForegroundColor Yellow
    $response = Read-Host "Apakah Anda ingin melanjutkan? (y/n)"
    if ($response -ne "y") {
        Write-Host "[CANCELLED] Dibatalkan oleh user" -ForegroundColor Red
        exit 0
    }
}
else {
    # Initialize Git repository
    Write-Host "Initializing Git repository..." -ForegroundColor Yellow
    git init
    Write-Host "[OK] Git repository initialized" -ForegroundColor Green
}

Write-Host ""

# Konfigurasi Git user (jika belum)
Write-Host "Checking Git configuration..." -ForegroundColor Yellow
$gitUserName = git config user.name
$gitUserEmail = git config user.email

if (-not $gitUserName) {
    Write-Host "[WARNING] Git user.name belum dikonfigurasi" -ForegroundColor Yellow
    $userName = Read-Host "Masukkan nama Anda (untuk Git commits)"
    git config user.name "$userName"
    Write-Host "[OK] Git user.name set to: $userName" -ForegroundColor Green
}

if (-not $gitUserEmail) {
    Write-Host "[WARNING] Git user.email belum dikonfigurasi" -ForegroundColor Yellow
    $userEmail = Read-Host "Masukkan email Anda (untuk Git commits)"
    git config user.email "$userEmail"
    Write-Host "[OK] Git user.email set to: $userEmail" -ForegroundColor Green
}

Write-Host ""

# Add files to staging
Write-Host "Adding files to Git..." -ForegroundColor Yellow
git add .
Write-Host "[OK] Files added to staging area" -ForegroundColor Green

Write-Host ""

# Show status
Write-Host "Git Status:" -ForegroundColor Yellow
git status --short

Write-Host ""

# Commit
Write-Host "Creating commit..." -ForegroundColor Yellow
$commitMessage = Read-Host "Masukkan commit message (tekan Enter untuk default)"
if (-not $commitMessage) {
    $commitMessage = "Initial commit: IoT MQTT-QuestDB-Grafana monitoring system"
}

git commit -m "$commitMessage"
Write-Host "[OK] Commit created successfully" -ForegroundColor Green

Write-Host ""

# Rename branch to main
Write-Host "Setting branch to 'main'..." -ForegroundColor Yellow
git branch -M main
Write-Host "[OK] Branch set to 'main'" -ForegroundColor Green

Write-Host ""

# Ask for GitHub repository URL
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "   GitHub Repository Setup" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "[IMPORTANT] Pastikan Anda sudah membuat repository di GitHub!" -ForegroundColor Yellow
Write-Host "   1. Buka: https://github.com/new" -ForegroundColor White
Write-Host "   2. Buat repository baru (JANGAN centang 'Add README')" -ForegroundColor White
Write-Host "   3. Copy URL repository (contoh: https://github.com/username/repo.git)" -ForegroundColor White
Write-Host ""

$repoUrl = Read-Host "Masukkan URL GitHub repository Anda"

if (-not $repoUrl) {
    Write-Host "[ERROR] URL repository tidak boleh kosong!" -ForegroundColor Red
    exit 1
}

# Cek apakah remote origin sudah ada
$remoteExists = git remote get-url origin 2>$null

if ($remoteExists) {
    Write-Host "[WARNING] Remote 'origin' sudah ada: $remoteExists" -ForegroundColor Yellow
    $response = Read-Host "Apakah Anda ingin menggantinya? (y/n)"
    if ($response -eq "y") {
        git remote remove origin
        git remote add origin $repoUrl
        Write-Host "[OK] Remote 'origin' updated" -ForegroundColor Green
    }
}
else {
    git remote add origin $repoUrl
    Write-Host "[OK] Remote 'origin' added: $repoUrl" -ForegroundColor Green
}

Write-Host ""

# Push to GitHub
Write-Host "Pushing to GitHub..." -ForegroundColor Yellow
Write-Host ""
Write-Host "[WARNING] AUTHENTICATION REQUIRED:" -ForegroundColor Yellow
Write-Host "   Jika diminta password, gunakan Personal Access Token, BUKAN password GitHub!" -ForegroundColor White
Write-Host "   Cara buat token: GitHub -> Settings -> Developer settings -> Personal access tokens" -ForegroundColor White
Write-Host ""

try {
    git push -u origin main
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Green
    Write-Host "   [SUCCESS] Project uploaded to GitHub!" -ForegroundColor Green
    Write-Host "============================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "Repository Anda: $repoUrl" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "   1. Buka repository di browser" -ForegroundColor White
    Write-Host "   2. Cek README.md sudah tampil dengan baik" -ForegroundColor White
    Write-Host "   3. Tambahkan screenshot Grafana dashboard (opsional)" -ForegroundColor White
    Write-Host "   4. Share project Anda!" -ForegroundColor White
    Write-Host ""
}
catch {
    Write-Host ""
    Write-Host "============================================" -ForegroundColor Red
    Write-Host "   [ERROR] Push to GitHub failed!" -ForegroundColor Red
    Write-Host "============================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Possible solutions:" -ForegroundColor Yellow
    Write-Host "   1. Pastikan URL repository benar" -ForegroundColor White
    Write-Host "   2. Gunakan Personal Access Token untuk authentication" -ForegroundColor White
    Write-Host "   3. Cek koneksi internet Anda" -ForegroundColor White
    Write-Host "   4. Pastikan repository di GitHub sudah dibuat" -ForegroundColor White
    Write-Host ""
    Write-Host "Untuk mencoba lagi secara manual:" -ForegroundColor Yellow
    Write-Host "   git push -u origin main" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}

Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
