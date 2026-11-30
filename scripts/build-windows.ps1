param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectDir
)

$ErrorActionPreference = "Stop"
$ProjectDir = [System.IO.Path]::GetFullPath($ProjectDir)
$VenvDir = Join-Path $ProjectDir ".build-venv"
$BuildDir = Join-Path $ProjectDir "build"
$DistDir = Join-Path $ProjectDir "dist"
$Requirements = Join-Path $ProjectDir "requirements.txt"
$EntryPoint = Join-Path $ProjectDir "app\main.py"

try {
    if (-not (Test-Path $Requirements)) { throw "requirements.txt was not found." }
    if (-not (Test-Path $EntryPoint)) { throw "app\main.py was not found." }

    $PythonCommand = $null
    $PythonPrefix = @()
    if (Get-Command py.exe -ErrorAction SilentlyContinue) {
        $PythonCommand = (Get-Command py.exe).Source
        $PythonPrefix = @("-3")
    } elseif (Get-Command python.exe -ErrorAction SilentlyContinue) {
        $PythonCommand = (Get-Command python.exe).Source
    } else {
        throw "Windows Python 3.11+ was not found. Install it and ensure py or python is on PATH."
    }

    $VersionText = & $PythonCommand @PythonPrefix -c "import sys; print('%d.%d' % sys.version_info[:2])"
    if ($LASTEXITCODE -ne 0) { throw "Could not query Windows Python version." }
    $Version = [version]$VersionText.Trim()
    if ($Version -lt [version]"3.11") {
        throw "Python 3.11 or newer is required. Detected $VersionText."
    }

    Write-Host "Using native Windows Python $VersionText"
    if (Test-Path $VenvDir) { Remove-Item $VenvDir -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $DistDir | Out-Null

    & $PythonCommand @PythonPrefix -m venv $VenvDir
    if ($LASTEXITCODE -ne 0) { throw "Could not create temporary Windows virtual environment." }

    $VenvPython = Join-Path $VenvDir "Scripts\python.exe"
    if (-not (Test-Path $VenvPython)) { throw "Temporary Windows Python was not created." }

    & $VenvPython -m pip install --upgrade pip
    if ($LASTEXITCODE -ne 0) { throw "Could not upgrade pip." }

    & $VenvPython -m pip install -r $Requirements pyinstaller
    if ($LASTEXITCODE -ne 0) { throw "Dependency installation failed." }

    Push-Location $ProjectDir
    try {
        $PyInstallerArgs = @(
            "-m", "PyInstaller", "--noconfirm", "--clean", "--onefile",
            "--windowed", "--name", "AETHER", "--distpath", $DistDir,
            "--workpath", $BuildDir, $EntryPoint
        )
        & $VenvPython @PyInstallerArgs
        if ($LASTEXITCODE -ne 0) { throw "PyInstaller failed." }
    } finally {
        Pop-Location
    }

    $ExePath = Join-Path $DistDir "AETHER.exe"
    if (-not (Test-Path $ExePath)) { throw "Build did not produce dist\AETHER.exe." }
    Write-Host "Created: $ExePath"
}
finally {
    # Always remove temporary environment and intermediate build files.
    # Keep dist/AETHER.exe and the generated AETHER.spec for future tuning.
    if (Test-Path $VenvDir) { Remove-Item $VenvDir -Recurse -Force }
    if (Test-Path $BuildDir) { Remove-Item $BuildDir -Recurse -Force }
}
