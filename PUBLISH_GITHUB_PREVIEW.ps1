$ErrorActionPreference = 'Stop'

$Archive = Join-Path $env:USERPROFILE 'Downloads\feroxo_FORPSI_FINAL_REFERENCE.zip'
$Project = 'C:\FeroxoPreview'

if (-not (Test-Path $Archive)) {
  throw "Archive not found: $Archive"
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  throw 'Git is not installed. Install Git for Windows, reopen PowerShell, then run this script again.'
}

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
  throw 'GitHub CLI (gh) is not installed. Run: winget install --id GitHub.cli ; then reopen PowerShell and run this script again.'
}

gh auth login --web --git-protocol https
$Owner = gh api user --jq .login
$RepoName = "feroxo-preview-$(Get-Date -Format 'yyyyMMdd-HHmm')"
$Repo = "$Owner/$RepoName"
$PreviewUrl = "https://$Owner.github.io/$RepoName/"

Remove-Item $Project -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path $Project | Out-Null
Expand-Archive -Path $Archive -DestinationPath $Project -Force
Set-Location $Project

git init
git checkout -b main
git config user.name $Owner
git config user.email "$Owner@users.noreply.github.com"
git add .
git commit -m 'Publish Feroxo preview'
gh repo create $Repo --public --source . --remote origin --push

@{
  build_type = 'legacy'
  source = @{ branch = 'main'; path = '/' }
} | ConvertTo-Json -Depth 5 | gh api --method POST "repos/$Repo/pages" --input - | Out-Null

Write-Host "GitHub repository: https://github.com/$Repo" -ForegroundColor Green
Write-Host "Preview URL: $PreviewUrl" -ForegroundColor Green
Write-Host 'GitHub Pages can take 1–3 minutes to publish the first build.' -ForegroundColor Yellow
Start-Sleep -Seconds 25
Start-Process $PreviewUrl
