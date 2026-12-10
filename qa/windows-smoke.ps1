[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$Installer)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$name = 'Sansan Vault Studio'
$sha256 = '9198cee651db1f7f925025c5f0751f75b283e7fdac0c622796be72834b0cdd05'
$library = Join-Path ([Environment]::GetFolderPath('MyPictures')) $name
if (Test-Path -LiteralPath $library) { throw 'Use a clean Windows test account so its default library is empty.' }
if (Get-Process -Name $name -ErrorAction SilentlyContinue) { throw 'Another instance of Studio is running.' }
if ((Get-FileHash -LiteralPath $Installer -Algorithm SHA256).Hash -ne $sha256) { throw 'Installer SHA-256 differs from the 0.4.0 release.' }

$testDir = Join-Path ([IO.Path]::GetTempPath()) ('StudioWindowsQA-' + [Guid]::NewGuid().ToString('N'))
$installDir = Join-Path $testDir 'app'
$profileDir = Join-Path $testDir 'profile'
[IO.Directory]::CreateDirectory($testDir) | Out-Null
$setup = Start-Process -FilePath $Installer -ArgumentList "/currentuser /S /D=$installDir" -PassThru -Wait
if ($setup.ExitCode -ne 0) { throw "NSIS exited $($setup.ExitCode)." }
$exe = Join-Path $installDir "$name.exe"
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { throw 'Installed EXE missing.' }
$asarHash = (Get-FileHash -LiteralPath (Join-Path $installDir 'resources\app.asar') -Algorithm SHA256).Hash
if ($asarHash -ne '439c2b3b9fc9cf6cba7cb910a8549ee80e3cf0cf0d70ff724e74c8ee827faea4') { throw 'Installed application payload differs from approved build.' }

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
$desktopApp = Start-Process -FilePath $exe -ArgumentList ('--force-renderer-accessibility --user-data-dir="{0}"' -f $profileDir) -PassThru

function Find-Widget([string]$Caption, [switch]$Button) {
    $deadline = (Get-Date).AddSeconds(50)
    $nameMatch = [System.Windows.Automation.PropertyCondition]::new([System.Windows.Automation.AutomationElement]::NameProperty, $Caption)
    $condition = $nameMatch
    if ($Button) {
        $buttonMatch = [System.Windows.Automation.PropertyCondition]::new([System.Windows.Automation.AutomationElement]::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)
        $condition = [System.Windows.Automation.AndCondition]::new($nameMatch, $buttonMatch)
    }
    do {
        $desktopApp.Refresh()
        if ($desktopApp.HasExited) { throw "Studio exited $($desktopApp.ExitCode) while waiting for '$Caption'." }
        $handle = $desktopApp.MainWindowHandle
        if ($handle -ne [IntPtr]::Zero) {
            try {
                $window = [System.Windows.Automation.AutomationElement]::FromHandle($handle)
                $widget = $window.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $condition)
                if ($null -ne $widget) { return $widget }
            } catch [System.Windows.Automation.ElementNotAvailableException] {
                # The accessibility subtree is recreated on each navigation.
            }
        }
        Start-Sleep -Milliseconds 350
    } while ((Get-Date) -lt $deadline)
    throw "Window control did not appear: $Caption"
}

function Invoke-Button([string]$Caption) {
    $element = Find-Widget $Caption -Button
    $invoke = $element.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
    $invoke.Invoke()
}

try {
    Invoke-Button '使用默认位置'
    Invoke-Button '先离线使用'
    Invoke-Button '体验示例分镜'
    $null = Find-Widget '抓取静帧' -Button
    $null = Find-Widget '11 项'
    if (-not (Test-Path -LiteralPath (Join-Path $library 'studio.sqlite3') -PathType Leaf)) { throw 'Library database missing.' }
    Invoke-Button '版本与授权'
    $null = Find-Widget '验证并激活' -Button
    $null = Find-Widget '免费版'
    $null = Find-Widget '一次买断'
    $null = Find-Widget '¥69.90'
    $null = Find-Widget '复制申请码' -Button
    [ordered]@{
        operatingSystem = (Get-CimInstance Win32_OperatingSystem).Caption
        architecture = $env:PROCESSOR_ARCHITECTURE
        installerSha256 = $sha256
        appAsarSha256 = $asarHash
        installed = $true
        nativeWindow = $true
        createdLibrary = $true
        importedExampleWith11Shots = $true
        freeLicensePage = $true
        buyoutPriceCNY = 69.90
        localDeviceRequestAvailable = $true
    } | ConvertTo-Json
} finally {
    if (-not $desktopApp.HasExited) {
        $null = $desktopApp.CloseMainWindow()
        if (-not $desktopApp.WaitForExit(10000)) { $desktopApp.Kill() }
    }
}
