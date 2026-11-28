# ============================================================================
#  一键把本项目推送到 GitHub
# ----------------------------------------------------------------------------
#  用法（在项目目录里跑）：
#     .\push-to-github.ps1 -RepoUrl https://github.com/<你的用户名>/ai-knowledge-card.git
#
#  第一次用之前，先在 GitHub 网页上把空仓库建好（不要勾 Initialize with README，
#  否则会多出一个 commit，push 时会冲突）。
#
#  如果不想用脚本：直接用 GitHub Desktop → File → Add local repository →
#  选这个文件夹 → Publish repository，效果一样。
# ============================================================================

param(
  [string]$RepoUrl,
  [string]$Branch = "main"
)

$ErrorActionPreference = "Stop"

# ---------- 1. 找 git ----------
# 优先用 PATH 里的；找不到再去找 GitHub Desktop 自带的那个。
# 注意：GitHub Desktop 的安装目录里带用户名（不同机器不一样），
# 所以这里只做动态扫描，不写死任何绝对路径。
function Resolve-Git {
  $onPath = Get-Command git -ErrorAction SilentlyContinue
  if ($onPath) { return $onPath.Source }

  $roots = @()
  foreach ($base in @($env:ProgramData, $env:LOCALAPPDATA)) {
    if (-not $base) { continue }
    $roots += (Join-Path $base "GitHubDesktop")
    # 有些安装器会把它放到 <ProgramData>\<用户名>\GitHubDesktop
    foreach ($dir in (Get-ChildItem $base -Directory -ErrorAction SilentlyContinue)) {
      $roots += (Join-Path $dir.FullName "GitHubDesktop")
    }
  }

  foreach ($root in $roots) {
    if (-not (Test-Path $root)) { continue }
    foreach ($app in (Get-ChildItem $root -Directory -Filter "app-*" -ErrorAction SilentlyContinue)) {
      $exe = Join-Path $app.FullName "resources\app\git\cmd\git.exe"
      if (Test-Path $exe) { return $exe }
    }
  }

  throw "没找到 git。装一个 https://git-scm.com/download/win 再跑这个脚本。"
}

$git = Resolve-Git
Write-Host "使用 git: $git" -ForegroundColor DarkGray

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $repoRoot

# ---------- 2. 确保是 git 仓库 ----------
if (-not (Test-Path (Join-Path $repoRoot ".git"))) {
  Write-Host "初始化仓库..." -ForegroundColor Cyan
  & $git init -b $Branch
}

# ---------- 3. 身份检查（没配过的话 git commit 会失败） ----------
$userName = (& $git config user.name) 2>$null
if (-not $userName) {
  Write-Warning "git 还没配置用户名，先执行："
  Write-Host '  git config --global user.name  "你的名字"' -ForegroundColor Yellow
  Write-Host '  git config --global user.email "你的邮箱"' -ForegroundColor Yellow
  throw "缺少 git 身份配置"
}

# ---------- 4. 提交所有改动 ----------
& $git add -A
$pending = (& $git status --porcelain)
if ($pending) {
  $msg = "chore: 更新演示页面 $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
  & $git commit -m $msg
  Write-Host "已提交：$msg" -ForegroundColor Green
} else {
  Write-Host "没有新的改动，跳过提交" -ForegroundColor DarkGray
}

# ---------- 5. 没有给仓库地址就打印下一步 ----------
if (-not $RepoUrl) {
  Write-Host ""
  Write-Host "本地仓库已经准备好了，还差最后一步：建远程仓库。" -ForegroundColor Cyan
  Write-Host ""
  Write-Host "  1) 打开 https://github.com/new"
  Write-Host "  2) 仓库名填 ai-knowledge-card，可见性选 Public"
  Write-Host "  3) 不要勾 Add a README / .gitignore / license"
  Write-Host "  4) 建好后把这行命令重跑一遍，带上地址："
  Write-Host ""
  Write-Host "     .\push-to-github.ps1 -RepoUrl https://github.com/<用户名>/ai-knowledge-card.git" -ForegroundColor Yellow
  Write-Host ""
  exit 0
}

# ---------- 6. 配置远程并推送 ----------
$remotes = (& $git remote) 2>$null
if ($remotes -contains "origin") {
  & $git remote set-url origin $RepoUrl
} else {
  & $git remote add origin $RepoUrl
}
Write-Host "origin -> $RepoUrl" -ForegroundColor DarkGray

Write-Host "推送中..." -ForegroundColor Cyan
& $git push -u origin $Branch

if ($LASTEXITCODE -eq 0) {
  Write-Host ""
  Write-Host "推送完成" -ForegroundColor Green
  Write-Host ""
  Write-Host "想开在线演示的话：" -ForegroundColor Cyan
  Write-Host "  仓库 Settings → Pages → Source 选 GitHub Actions"
  Write-Host "  workflow 跑完地址就是：https://<用户名>.github.io/ai-knowledge-card/"
} else {
  Write-Host ""
  Write-Host "推送失败。常见原因：" -ForegroundColor Yellow
  Write-Host "  · 远程仓库不是空的（建的时候勾了 README）→ 先 git pull --rebase origin $Branch"
  Write-Host "  · 没登录 GitHub → 会弹出登录窗口，跟着走完即可"
}
