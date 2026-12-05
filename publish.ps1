<#
    publish.ps1 — one-shot GitHub publish for nightfall

    usage:
        $env:GITHUB_TOKEN = "ghp_xxx"
        .\publish.ps1

    options:
        -Repo "nightfall-bloxstrike"   repository name
        -Private                       create the repo private
        -Force                         reuse/overwrite existing repo content

    what it does:
        1. resolves your account from the token
        2. creates the repo through the GitHub REST API
        3. rewrites the loader tokens in src/init.lua
        4. commits and pushes everything with your token
#>

[CmdletBinding()]
param(
    [string]$Repo = "nightfall-bloxstrike",
    [string]$Description = "NIGHTFALL - BloxStrike multi-file script: aimbot, silent aim, triggerbot, ESP, combat, movement",
    [string]$Token = $env:GITHUB_TOKEN,
    [switch]$Private,
    [switch]$Force,
    [switch]$Open
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

function Say($message, $color = "Gray") {
    Write-Host $message -ForegroundColor $color
}

function Fail($message) {
    Write-Host "error: $message" -ForegroundColor Red
    exit 1
}

# --- prerequisites -------------------------------------------
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Fail "git is not installed or not in PATH"
}

if ([string]::IsNullOrWhiteSpace($Token)) {
    Say "no GITHUB_TOKEN in env - reading the stored git credential" "DarkGray"
    $probe = "protocol=https`nhost=github.com`n`n" | git -c credential.helper=wincred credential fill 2>$null
    $probeText = ($probe | Out-String)
    $match = [regex]::Match($probeText, "password=(\S+)")
    if ($match.Success) {
        $Token = $match.Groups[1].Value
    }
}

if ([string]::IsNullOrWhiteSpace($Token)) {
    Say "no token found." "Yellow"
    Say "create one at https://github.com/settings/tokens (scope: repo)"
    $secure = Read-Host "paste token" -AsSecureString
    $Token = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    )
}

$headers = @{
    Authorization          = "Bearer $Token"
    Accept                 = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
    "User-Agent"           = "nightfall-publisher"
}

# --- identity -------------------------------------------------
Say "resolving account..." "DarkGray"
try {
    $user = Invoke-RestMethod -Uri "https://api.github.com/user" -Headers $headers -Method Get
} catch {
    Fail "token rejected by GitHub ($($_.Exception.Message))"
}
$owner = $user.login
Say "account: $owner" "Green"

# --- repo -----------------------------------------------------
$exists = $false
try {
    $null = Invoke-RestMethod -Uri "https://api.github.com/repos/$owner/$Repo" -Headers $headers -Method Get
    $exists = $true
} catch {
    $exists = $false
}

if ($exists) {
    if (-not $Force) {
        Fail "repo $owner/$Repo already exists - rerun with -Force to push into it"
    }
    Say "repo exists, reusing" "Yellow"
} else {
    $payload = @{
        name        = $Repo
        description = $Description
        private     = [bool]$Private
        auto_init   = $false
    } | ConvertTo-Json

    try {
        $null = Invoke-RestMethod `
            -Uri "https://api.github.com/user/repos" `
            -Headers $headers -Method Post `
            -Body $payload -ContentType "application/json"
        Say "repo created" "Green"
    } catch {
        Fail "repo creation failed ($($_.Exception.Message))"
    }
}

$remote = "https://github.com/$owner/$Repo"

# --- loader tokens -------------------------------------------
$initPath = Join-Path $root "src\init.lua"
$init = Get-Content $initPath -Raw
$init = $init -replace "__NF_OWNER__", $owner -replace "__NF_REPO__", $Repo
# no BOM: loadstring chokes on it inside Roblox
[System.IO.File]::WriteAllText($initPath, $init, (New-Object System.Text.UTF8Encoding($false)))
Say "loader pointed at $remote/main/src/" "Green"

# --- git ------------------------------------------------------
if (-not (Test-Path (Join-Path $root ".git"))) {
    git init -b main | Out-Null
    Say "git initialised" "DarkGray"
}

$hasName = git config user.name
if ([string]::IsNullOrWhiteSpace($hasName)) {
    git config user.name $owner
    git config user.email "$owner@users.noreply.github.com"
}

git add -A

$staged = git diff --cached --name-only
if ([string]::IsNullOrWhiteSpace($staged)) {
    Say "nothing new to commit" "Yellow"
} else {
    git commit -m "nightfall: bloxstrike build" | Out-Null
    Say "committed" "DarkGray"
}

if (git remote | Select-String -Quiet "^origin$") {
    git remote set-url origin $remote
} else {
    git remote add origin $remote
}

# token never lands in .git/config - passed per push only
$pushUrl = "https://x-access-token:$Token@github.com/$owner/$Repo.git"
Say "pushing..." "DarkGray"
git push $pushUrl HEAD:main --force | Out-Null
if ($LASTEXITCODE -ne 0) {
    Fail "push failed"
}

Say ""
Say "live: $remote" "Green"
Say "load: loadstring(game:HttpGet(`"$remote/raw/main/src/init.lua`"))()" "Cyan"
Say ""

if ($Open) {
    Start-Process $remote
}
