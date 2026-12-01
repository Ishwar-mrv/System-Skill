<#
.SYNOPSIS
Installs the heavy-project-coding skill and project rules into a project or global agent directory.

.EXAMPLE
.\install.ps1 -Project . -Tool all
.\install.ps1 -Global -Tool claude,antigravity
.\install.ps1 -Project C:\path\to\app -Hooks -Docs
#>
[CmdletBinding()]
param(
  [ValidateSet('claude', 'antigravity', 'agents', 'cursor', 'copilot', 'codex', 'all')]
  [string[]]$Tool = @('all'),
  [string]$Project = '.',
  [switch]$Global,
  [switch]$Lite,
  [switch]$Hooks,
  [switch]$Docs,
  [switch]$Force,
  [string]$RepoUrl = 'https://github.com/Ishwar-mrv/System-Skill.git'
)

$ErrorActionPreference = 'Stop'

function Copy-FileSafe {
  param(
    [string]$Source,
    [string]$Destination,
    [switch]$Overwrite
  )
  $parent = Split-Path -Parent $Destination
  if ($parent -and -not (Test-Path -LiteralPath $parent)) {
    New-Item -ItemType Directory -Path $parent -Force | Out-Null
  }
  if ((Test-Path -LiteralPath $Destination) -and -not $Overwrite) {
    Write-Host "Skipped (exists): $Destination (use -Force to overwrite)"
    return
  }
  Copy-Item -LiteralPath $Source -Destination $Destination -Force
  Write-Host "Installed: $Destination"
}

function Copy-SkillFolder {
  param(
    [string]$SkillSource,
    [string]$SkillsRoot
  )
  if (-not (Test-Path -LiteralPath $SkillsRoot)) {
    New-Item -ItemType Directory -Path $SkillsRoot -Force | Out-Null
  }
  $dest = Join-Path $SkillsRoot 'heavy-project-coding'
  # Remove existing skill directory first to avoid nested heavy-project-coding\heavy-project-coding on PS 5.1.
  if (Test-Path -LiteralPath $dest) {
    Remove-Item -LiteralPath $dest -Recurse -Force
  }
  Copy-Item -LiteralPath $SkillSource -Destination $SkillsRoot -Recurse -Force
  Write-Host "Installed skill: $dest"
}

function Resolve-SourceRoot {
  param([string]$Url)
  if ($PSScriptRoot) {
    $localSkill = Join-Path $PSScriptRoot 'heavy-project-coding\SKILL.md'
    if (Test-Path -LiteralPath $localSkill) {
      return @{ Path = $PSScriptRoot; Temp = $false }
    }
  }
  $gitCmd = Get-Command git -ErrorAction SilentlyContinue
  if (-not $gitCmd) {
    throw "git is required to download $Url. Install Git and re-run."
  }
  $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("system-skill-" + [Guid]::NewGuid().ToString('N'))
  Write-Host "Downloading skill from $Url..."
  & git clone --depth 1 --quiet $Url $tmp
  if ($LASTEXITCODE -ne 0) {
    throw "Failed to clone $Url"
  }
  return @{ Path = $tmp; Temp = $true }
}

function Find-BashPath {
  $bash = Get-Command bash -ErrorAction SilentlyContinue
  if ($bash) { return $bash.Source }
  $gitBash = 'C:\Program Files\Git\bin\bash.exe'
  if (Test-Path -LiteralPath $gitBash) { return $gitBash }
  return $null
}

$expandedTools = New-Object System.Collections.Generic.HashSet[string]
foreach ($t in $Tool) {
  $norm = $t.ToLowerInvariant()
  if ($norm -eq 'all') {
    foreach ($item in @('claude', 'antigravity', 'cursor', 'copilot')) {
      [void]$expandedTools.Add($item)
    }
  } elseif ($norm -eq 'agents') {
    [void]$expandedTools.Add('antigravity')
  } else {
    [void]$expandedTools.Add($norm)
  }
}

$sourceInfo = Resolve-SourceRoot -Url $RepoUrl
$srcRoot = $sourceInfo.Path

try {
  $skillSrc = Join-Path $srcRoot 'heavy-project-coding'
  $rulesSrc = if ($Lite) {
    Join-Path $srcRoot 'heavy-project-coding\assets\lite\AGENTS-lite.md'
  } else {
    Join-Path $srcRoot 'AGENTS.md'
  }

  if ($Global) {
    $homeDir = $HOME
    if ($expandedTools.Contains('claude')) {
      Copy-SkillFolder -SkillSource $skillSrc -SkillsRoot (Join-Path $homeDir '.claude\skills')
    }
    if ($expandedTools.Contains('antigravity') -or $expandedTools.Contains('codex')) {
      Copy-SkillFolder -SkillSource $skillSrc -SkillsRoot (Join-Path $homeDir '.agents\skills')
    }
    if ($expandedTools.Contains('cursor') -or $expandedTools.Contains('copilot')) {
      Write-Host "Note: cursor and copilot rules are project-scoped. Run without -Global inside a project."
    }
    if ($Hooks -or $Docs) {
      Write-Host "Note: -Hooks and -Docs only apply to project installs (without -Global)."
    }
  } else {
    if (-not (Test-Path -LiteralPath $Project)) {
      New-Item -ItemType Directory -Path $Project -Force | Out-Null
    }
    $targetRoot = (Resolve-Path -LiteralPath $Project).Path

    if ($expandedTools.Contains('claude')) {
      Copy-SkillFolder -SkillSource $skillSrc -SkillsRoot (Join-Path $targetRoot '.claude\skills')
      if (-not $Lite) {
        Copy-FileSafe -Source (Join-Path $srcRoot 'examples\claude-code\CLAUDE.md') -Destination (Join-Path $targetRoot 'CLAUDE.md') -Overwrite:$Force
        Copy-FileSafe -Source (Join-Path $srcRoot 'examples\claude-code\settings.json') -Destination (Join-Path $targetRoot '.claude\settings.json') -Overwrite:$Force
      }
    }

    if ($expandedTools.Contains('antigravity') -or $expandedTools.Contains('codex')) {
      Copy-SkillFolder -SkillSource $skillSrc -SkillsRoot (Join-Path $targetRoot '.agents\skills')
      Copy-FileSafe -Source $rulesSrc -Destination (Join-Path $targetRoot 'AGENTS.md') -Overwrite:$Force
      if ($Lite) {
        $cardsSrc = Join-Path $srcRoot 'heavy-project-coding\assets\lite\cards'
        $cardsDest = Join-Path $targetRoot 'cards'
        if (-not (Test-Path -LiteralPath $cardsDest) -or $Force) {
          if (Test-Path -LiteralPath $cardsDest) {
            Remove-Item -LiteralPath $cardsDest -Recurse -Force
          }
          Copy-Item -LiteralPath $cardsSrc -Destination $targetRoot -Recurse -Force
          Write-Host "Installed: $cardsDest"
        } else {
          Write-Host "Skipped (exists): $cardsDest (use -Force to overwrite)"
        }
      }
    }

    if ($expandedTools.Contains('cursor')) {
      Copy-FileSafe -Source $rulesSrc -Destination (Join-Path $targetRoot '.cursorrules') -Overwrite:$Force
    }

    if ($expandedTools.Contains('copilot')) {
      Copy-FileSafe -Source $rulesSrc -Destination (Join-Path $targetRoot '.github\copilot-instructions.md') -Overwrite:$Force
    }

    if ($Docs) {
      $templates = @('PLAN.md', 'TASKS.md', 'CHANGELOG.md', 'README.md')
      foreach ($tpl in $templates) {
        Copy-FileSafe -Source (Join-Path $srcRoot "heavy-project-coding\assets\docs-templates\$tpl") -Destination (Join-Path $targetRoot "docs\$tpl") -Overwrite:$Force
      }
      Copy-FileSafe -Source (Join-Path $srcRoot 'heavy-project-coding\assets\starter\gitignore.template') -Destination (Join-Path $targetRoot '.gitignore') -Overwrite:$Force
    }

    if ($Hooks) {
      $gitDir = Join-Path $targetRoot '.git'
      $bashExe = Find-BashPath
      if (-not (Test-Path -LiteralPath $gitDir)) {
        Write-Host "Skipped hooks: $targetRoot is not a git repo (run 'git init' first)."
      } elseif (-not $bashExe) {
        Write-Host "Skipped hooks: bash not found. Run Git Bash: bash heavy-project-coding/scripts/install-hooks.sh `"$targetRoot`""
      } else {
        $hookScript = Join-Path $srcRoot 'heavy-project-coding\scripts\install-hooks.sh'
        & $bashExe $hookScript $targetRoot
      }
    }
  }

  Write-Host "Done."
} finally {
  if ($sourceInfo.Temp -and (Test-Path -LiteralPath $srcRoot)) {
    Remove-Item -LiteralPath $srcRoot -Recurse -Force -ErrorAction SilentlyContinue
  }
}
