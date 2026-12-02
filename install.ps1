<#
.SYNOPSIS
Installs the web-skill skill into Claude Code, Codex, Antigravity, Cursor and GitHub Copilot.

.DESCRIPTION
Read this file before you run it. Use -DryRun first to see what would change.
Skill folders go to: Claude .claude\skills, Codex and Cursor .agents\skills,
Antigravity .agents\skills (project) or ~\.gemini\config\skills (global), Copilot .github\skills.
An existing skill is only replaced with -Force, and the old copy is backed up first.

.EXAMPLE
.\install.ps1 -Global -DryRun
.\install.ps1 -Global -Tool claude,codex,antigravity,cursor
.\install.ps1 -Project . -Tool codex,antigravity,cursor -Rules -Docs -Hooks
.\install.ps1 -Global -Ref v1.0.0
#>
[CmdletBinding()]
param(
  [ValidateSet('claude', 'codex', 'antigravity', 'cursor', 'copilot', 'all')]
  [string[]]$Tool = @('all'),
  [string]$Project = '.',
  [switch]$Global,
  [switch]$Rules,
  [switch]$Lite,
  [switch]$Docs,
  [switch]$Hooks,
  [switch]$Force,
  [switch]$DryRun,
  [string]$Ref = '',
  [string]$Source = '',
  [string]$RepoUrl = 'https://github.com/Ishwar-mrv/System-Skill.git'
)

$ErrorActionPreference = 'Stop'
$SkillName = 'web-skill'
$State = @{ Done = @() }

function Backup-Path {
  param([string]$Path, [string]$BackupRoot)
  $stamp = Get-Date -Format 'yyyyMMddHHmmss'
  $leaf = Split-Path -Leaf $Path
  $dest = Join-Path $BackupRoot ($leaf + '-' + $stamp)
  if ($DryRun) { Write-Host "DRY RUN: move $Path to $dest"; return }
  New-Item -ItemType Directory -Path $BackupRoot -Force | Out-Null
  Move-Item -LiteralPath $Path -Destination $dest
  Write-Host "Old copy moved to $dest"
}

function Copy-FileSafe {
  param([string]$From, [string]$To)
  if (-not (Test-Path -LiteralPath $From)) { Write-Host "Missing in source, skipped: $From"; return }
  if (Test-Path -LiteralPath $To) {
    if (-not $Force) { Write-Host "Skipped (exists): $To   (use -Force, the old file is backed up)"; return }
    $stamp = Get-Date -Format 'yyyyMMddHHmmss'
    if ($DryRun) { Write-Host "DRY RUN: back up $To" } else { Copy-Item -LiteralPath $To -Destination ($To + '.bak-' + $stamp) }
  }
  if ($DryRun) { Write-Host "DRY RUN: copy $From to $To"; return }
  $parent = Split-Path -Parent $To
  if ($parent -and -not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
  Copy-Item -LiteralPath $From -Destination $To -Force
  Write-Host "Installed: $To"
}

function Install-Skill {
  param([string]$Root, [string]$Src)
  $dest = Join-Path $Root $SkillName
  if ($State.Done -contains $dest) { return }
  $State.Done = $State.Done + $dest
  if (Test-Path -LiteralPath $dest) {
    if (-not $Force) {
      Write-Host "Skipped (already installed): $dest   (use -Force to update, the old copy is backed up)"
      return
    }
    Backup-Path -Path $dest -BackupRoot (Join-Path (Split-Path -Parent $Root) 'skill-backups')
  }
  if ($DryRun) { Write-Host "DRY RUN: copy $Src to $dest"; return }
  New-Item -ItemType Directory -Path $Root -Force | Out-Null
  Copy-Item -LiteralPath $Src -Destination $dest -Recurse -Force
  $skillFile = Join-Path $dest 'SKILL.md'
  if (-not (Test-Path -LiteralPath $skillFile)) { throw "Install check failed: $skillFile is missing" }
  $head = Get-Content -LiteralPath $skillFile -TotalCount 5
  if (-not ($head -match ('^name:\s*' + $SkillName + '\s*$'))) { throw "Install check failed: name in SKILL.md is not $SkillName" }
  Write-Host "Installed: $dest"
}

function Find-GitBash {
  $candidates = @()
  if ($env:ProgramFiles) { $candidates += (Join-Path $env:ProgramFiles 'Git\bin\bash.exe') }
  if (${env:ProgramFiles(x86)}) { $candidates += (Join-Path ${env:ProgramFiles(x86)} 'Git\bin\bash.exe') }
  if ($env:LOCALAPPDATA) { $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\Git\bin\bash.exe') }
  foreach ($c in $candidates) { if (Test-Path -LiteralPath $c) { return $c } }
  $cmd = Get-Command bash -ErrorAction SilentlyContinue
  if ($cmd -and ($cmd.Source -notmatch '\\System32\\')) { return $cmd.Source }
  return $null
}

function Resolve-Source {
  if ($Source) {
    if (-not (Test-Path -LiteralPath (Join-Path $Source ($SkillName + '\SKILL.md')))) { throw "No $SkillName\SKILL.md in $Source" }
    return @{ Path = (Resolve-Path -LiteralPath $Source).Path; Temp = $false; Commit = '' }
  }
  if ($PSScriptRoot) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot ($SkillName + '\SKILL.md'))) {
      return @{ Path = $PSScriptRoot; Temp = $false; Commit = '' }
    }
  }
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'git is required to download the skill. Install Git, or download the repo zip, unzip it and run install.ps1 inside it.'
  }
  $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('web-skill-' + [Guid]::NewGuid().ToString('N'))
  Write-Host "Downloading $RepoUrl ..."
  $prev = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  if ($Ref) {
    & git clone --depth 1 --quiet --branch $Ref $RepoUrl $tmp 2>$null | Out-Null
  } else {
    & git clone --depth 1 --quiet $RepoUrl $tmp 2>$null | Out-Null
  }
  $code = $LASTEXITCODE
  $commit = ''
  if ($code -eq 0) { $commit = ('' + (& git -C $tmp rev-parse --short HEAD 2>$null)).Trim() }
  $ErrorActionPreference = $prev
  if ($code -ne 0) { throw "git clone failed for $RepoUrl" }
  return @{ Path = $tmp; Temp = $true; Commit = $commit }
}

# tools to install
$wanted = New-Object System.Collections.Generic.List[string]
foreach ($t in $Tool) {
  $n = $t.ToLowerInvariant()
  if ($n -eq 'all') {
    foreach ($x in @('claude', 'codex', 'antigravity', 'cursor', 'copilot')) { if (-not $wanted.Contains($x)) { $wanted.Add($x) } }
  } elseif (-not $wanted.Contains($n)) {
    $wanted.Add($n)
  }
}

$userHome = [Environment]::GetFolderPath('UserProfile')
$targetRoot = $null

function Get-SkillsRoot {
  param([string]$ToolName)
  if ($Global) {
    switch ($ToolName) {
      'claude'      { return (Join-Path $userHome '.claude\skills') }
      'codex'       { return (Join-Path $userHome '.agents\skills') }
      'cursor'      { return (Join-Path $userHome '.agents\skills') }
      'antigravity' { return (Join-Path $userHome '.gemini\config\skills') }
      'copilot'     { return (Join-Path $userHome '.copilot\skills') }
    }
  } else {
    switch ($ToolName) {
      'claude'      { return (Join-Path $targetRoot '.claude\skills') }
      'codex'       { return (Join-Path $targetRoot '.agents\skills') }
      'antigravity' { return (Join-Path $targetRoot '.agents\skills') }
      'cursor'      { return (Join-Path $targetRoot '.agents\skills') }
      'copilot'     { return (Join-Path $targetRoot '.github\skills') }
    }
  }
}

$info = Resolve-Source
$srcRoot = $info.Path

try {
  $skillSrc = Join-Path $srcRoot $SkillName

  if (-not $Global) {
    if (-not (Test-Path -LiteralPath $Project)) {
      if ($DryRun) { Write-Host "DRY RUN: create folder $Project" } else { New-Item -ItemType Directory -Path $Project -Force | Out-Null }
    }
    if (Test-Path -LiteralPath $Project) { $targetRoot = (Resolve-Path -LiteralPath $Project).Path } else { $targetRoot = $Project }
  }

  foreach ($t in $wanted) {
    Install-Skill -Root (Get-SkillsRoot -ToolName $t) -Src $skillSrc
  }

  if (-not $Global) {
    if ($Rules) {
      if ($Lite) { $rulesSrc = Join-Path $skillSrc 'assets\lite\AGENTS-lite.md' } else { $rulesSrc = Join-Path $srcRoot 'AGENTS.md' }
      Copy-FileSafe -From $rulesSrc -To (Join-Path $targetRoot 'AGENTS.md')

      if ($Lite) {
        $cardsSrc = Join-Path $skillSrc 'assets\lite\cards'
        $cardsDest = Join-Path $targetRoot 'cards'
        if ((Test-Path -LiteralPath $cardsDest) -and (-not $Force)) {
          Write-Host "Skipped (exists): $cardsDest"
        } elseif ($DryRun) {
          Write-Host "DRY RUN: copy $cardsSrc to $cardsDest"
        } else {
          if (Test-Path -LiteralPath $cardsDest) { Backup-Path -Path $cardsDest -BackupRoot (Join-Path $targetRoot '.skill-backups') }
          Copy-Item -LiteralPath $cardsSrc -Destination $cardsDest -Recurse
          Write-Host "Installed: $cardsDest"
        }
      }

      if ($wanted.Contains('claude')) {
        Copy-FileSafe -From (Join-Path $srcRoot 'examples\claude-code\CLAUDE.md') -To (Join-Path $targetRoot 'CLAUDE.md')
        $settingsTo = Join-Path $targetRoot '.claude\settings.json'
        if (Test-Path -LiteralPath $settingsTo) {
          Write-Host "Left untouched: $settingsTo. To add the reminder hook, merge the hooks block from examples/claude-code/settings.json in the repo by hand."
        } else {
          Copy-FileSafe -From (Join-Path $srcRoot 'examples\claude-code\settings.json') -To $settingsTo
        }
      }
      if ($wanted.Contains('copilot')) {
        Copy-FileSafe -From $rulesSrc -To (Join-Path $targetRoot '.github\copilot-instructions.md')
      }
    }

    if ($Docs) {
      foreach ($f in @('PLAN.md', 'TASKS.md', 'CHANGELOG.md', 'README.md')) {
        Copy-FileSafe -From (Join-Path $skillSrc ('assets\docs-templates\' + $f)) -To (Join-Path $targetRoot ('docs\' + $f))
      }
      Copy-FileSafe -From (Join-Path $skillSrc 'assets\starter\gitignore.template') -To (Join-Path $targetRoot '.gitignore')
    }

    if ($Hooks) {
      if (-not (Test-Path -LiteralPath (Join-Path $targetRoot '.git'))) {
        Write-Host "Skipped hooks: $targetRoot is not a git repo (run git init first)."
      } else {
        $bashExe = Find-GitBash
        if (-not $bashExe) {
          Write-Host 'Skipped hooks: Git Bash not found. Install Git for Windows, then run: bash web-skill/scripts/install-hooks.sh <project folder>'
        } elseif ($DryRun) {
          Write-Host "DRY RUN: run install-hooks.sh with $bashExe"
        } else {
          $hookScript = (Join-Path $skillSrc 'scripts\install-hooks.sh') -replace '\\', '/'
          $projectPosix = $targetRoot -replace '\\', '/'
          & $bashExe $hookScript $projectPosix
          if ($LASTEXITCODE -ne 0) { Write-Host 'Hooks: install-hooks.sh reported a problem, see the message above.' }
        }
      }
    }
  } elseif ($Rules -or $Docs -or $Hooks) {
    Write-Host 'Note: -Rules, -Docs and -Hooks apply to project installs only (leave out -Global).'
  }

  $commitText = ''
  if ($info.Commit) { $commitText = ' Installed from commit ' + $info.Commit + '.' }
  Write-Host ('Done.' + $commitText)
  if ($DryRun) {
    Write-Host 'This was a dry run, nothing changed.'
  } else {
    Write-Host "Restart your AI tool and check that $SkillName appears in its skills list."
  }
} finally {
  if ($info.Temp -and (Test-Path -LiteralPath $srcRoot)) {
    Remove-Item -LiteralPath $srcRoot -Recurse -Force -ErrorAction SilentlyContinue
  }
}
