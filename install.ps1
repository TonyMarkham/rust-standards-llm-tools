# Installs this repository's Claude Code skills into a git repository, from
# this repository's files on GitHub. Nothing is installed outside that
# repository. The Windows counterpart of install.sh.
#
#   irm https://raw.githubusercontent.com/TonyMarkham/rust-standards-llm-tools/main/install.ps1 | iex
#   powershell -ExecutionPolicy Bypass -File install.ps1 [-Ref <git ref>] [-Repo <path>]
#
# Installs into <repo>\.claude\skills\:
#   rust-standards\    the skill
#
# Skill files are overwritten with the versions at <ref>.
#
# Options (or environment variables, which also work with `irm | iex`):
#   -Ref <git ref>   branch, tag or commit of rust-standards-llm-tools to
#                    install from (RUST_STANDARDS_LLM_TOOLS_REF, default: main)
#   -Repo <path>     the git repository to install into
#                    (RUST_STANDARDS_LLM_TOOLS_REPO, default: the repository
#                    containing the current directory)
#
# RUST_STANDARDS_LLM_TOOLS_BASE_URL replaces
# https://raw.githubusercontent.com/TonyMarkham/rust-standards-llm-tools/<ref>,
# for a mirror or for testing against a local copy (a file:/// URL works).
#
# Runs on Windows PowerShell 5.1 and PowerShell 7. A failure throws rather than
# exits, so a failed `irm | iex` install never closes the user's shell.

param(
    [string]$Ref = $(if ($env:RUST_STANDARDS_LLM_TOOLS_REF) { $env:RUST_STANDARDS_LLM_TOOLS_REF } else { "main" }),
    [string]$Repo = $(if ($env:RUST_STANDARDS_LLM_TOOLS_REPO) { $env:RUST_STANDARDS_LLM_TOOLS_REPO } else { "." }),
    [switch]$Help
)

$ErrorActionPreference = "Stop"

$SourceRepo = "TonyMarkham/rust-standards-llm-tools"
$SkillsDir = ".claude/skills"
$DownloadAttempts = 3

# Every file of every skill, relative to skills/ in this repository. Raw GitHub
# URLs cannot list a directory, so a file missing here is not installed. Keep
# this list the same as SKILL_FILES in install.sh.
$SkillFiles = @(
    "rust-standards/SKILL.md"
)

function Fail([string]$Message) {
    throw "FAIL: install rust-standards-llm-tools: $Message"
}

# Turns a path written with forward slashes into one for this platform.
function ConvertTo-LocalPath([string]$Path) {
    return $Path.Replace("/", [IO.Path]::DirectorySeparatorChar)
}

# Downloads one URL to a file, retrying a failed attempt. WebClient is used
# rather than Invoke-WebRequest because it also reads file:/// URLs, in both
# Windows PowerShell and PowerShell 7.
function Save-Url([string]$Url, [string]$Destination) {
    $client = New-Object System.Net.WebClient
    try {
        for ($attempt = 1; ; $attempt++) {
            try {
                $client.DownloadFile($Url, $Destination)
                return
            } catch {
                if ($attempt -ge $DownloadAttempts) {
                    throw
                }
                Start-Sleep -Seconds 1
            }
        }
    } finally {
        $client.Dispose()
    }
}

# Runs a native command with $ErrorActionPreference relaxed. Windows PowerShell
# 5.1 otherwise turns anything the command writes to stderr into a terminating
# error, even when that stream is redirected. The caller reads $LASTEXITCODE.
function Invoke-Native([scriptblock]$Command) {
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        & $Command
    } finally {
        $ErrorActionPreference = $previous
    }
}

if ($Help) {
    Write-Host @"
usage: install.ps1 [-Ref <git ref>] [-Repo <path>]

  -Ref <git ref>   branch, tag or commit of rust-standards-llm-tools to install from (default: main)
  -Repo <path>     git repository to install into (default: the current one)

Installs the rust-standards skill into <repo>\.claude\skills\.
"@
    return
}

$BaseUrl = if ($env:RUST_STANDARDS_LLM_TOOLS_BASE_URL) {
    $env:RUST_STANDARDS_LLM_TOOLS_BASE_URL.TrimEnd("/")
} else {
    "https://raw.githubusercontent.com/$SourceRepo/$Ref"
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Fail "needs git to find the repository to install into."
}

$RepoRoot = Invoke-Native { & git -C $Repo rev-parse --show-toplevel 2>$null }
if ($LASTEXITCODE -ne 0 -or -not $RepoRoot) {
    Fail "'$Repo' is not inside a git repository; run this from your repository or pass -Repo <path>."
}
$RepoRoot = ConvertTo-LocalPath ([string]$RepoRoot).Trim()

# GitHub refuses TLS 1.0 and 1.1, which Windows PowerShell 5.1 may still default to.
if ($PSVersionTable.PSVersion.Major -lt 6) {
    [Net.ServicePointManager]::SecurityProtocol =
        [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
}

$TempDir = Join-Path ([IO.Path]::GetTempPath()) ("rust-standards-llm-tools-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $TempDir | Out-Null

try {
    # Download everything first, so a failed download leaves the repository as it was.
    foreach ($file in $SkillFiles) {
        $url = "$BaseUrl/skills/$file"
        $destination = Join-Path $TempDir (ConvertTo-LocalPath "skills/$file")
        New-Item -ItemType Directory -Force -Path (Split-Path $destination) | Out-Null
        Write-Host "  downloading $url"
        try {
            Save-Url $url $destination
        } catch {
            Fail "could not download $url; check that '$Ref' exists and has skills/$file."
        }
    }

    # Install the skill files.
    foreach ($file in $SkillFiles) {
        $source = Join-Path $TempDir (ConvertTo-LocalPath "skills/$file")
        $destination = Join-Path $RepoRoot (ConvertTo-LocalPath "$SkillsDir/$file")
        try {
            New-Item -ItemType Directory -Force -Path (Split-Path $destination) | Out-Null
            Copy-Item -Force -Path $source -Destination $destination
        } catch {
            Fail "could not write $destination."
        }
    }

    Write-Host "PASS: installed rust-standards to $(Join-Path $RepoRoot (ConvertTo-LocalPath $SkillsDir))" -ForegroundColor Green
} finally {
    Remove-Item -Recurse -Force -Path $TempDir -ErrorAction SilentlyContinue
}
