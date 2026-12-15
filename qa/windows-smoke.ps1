[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$Installer)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$sha256 = (Get-FileHash -LiteralPath $Installer -Algorithm SHA256).Hash
# Accept only the frozen installers. The workflow can stage either asset under the same file name.
switch ($sha256) {
    '7d2794755d69f26247a50062df81f440e79d9baeb101ee151f5a20a04f9cd860' {
        $beta = $true
        $name = 'Sansan Vault Studio Beta'
        $expectedAsar = '9b512a0272658fb4eca31364b21265021e2bf1a1325000225a67887fd21e439a'
    }
    '1c121597e1e5397b67d12dbb57efaac9e921cdfdaeae10ecc4a677f4129ece4c' {
        $beta = $true
        $name = 'Sansan Vault Studio Beta'
        $expectedAsar = 'd35883e340e4d985603fbd938e13f2760be640c33cc47f704b29136343e72cc4'
    }
    'a9c215a10c74ac1364af4bc2114c23ba3883610885ebd0e6c7b4da70e1f26b3e' {
        $beta = $true
        $name = 'Sansan Vault Studio Beta'
        $expectedAsar = 'b4ab4b66db6b8fad2ca97d57e019c1521055603086bd979b135d131d39f1809e'
    }
    '9198cee651db1f7f925025c5f0751f75b283e7fdac0c622796be72834b0cdd05' {
        $beta = $false
        $name = 'Sansan Vault Studio'
        $expectedAsar = '439c2b3b9fc9cf6cba7cb910a8549ee80e3cf0cf0d70ff724e74c8ee827faea4'
    }
    default { throw 'Installer hash does not match an approved build.' }
}
$library = Join-Path ([Environment]::GetFolderPath('MyPictures')) $name
if (Test-Path -LiteralPath $library) { throw 'Use a clean Windows test account so its default library is empty.' }
if (Get-Process -Name $name -ErrorAction SilentlyContinue) { throw 'Another instance of Studio is running.' }

$testDir = Join-Path ([IO.Path]::GetTempPath()) ('StudioWindowsQA-' + [Guid]::NewGuid().ToString('N'))
$installDir = Join-Path $testDir 'app'
$profileDir = Join-Path $testDir 'profile'
[IO.Directory]::CreateDirectory($testDir) | Out-Null
$setup = Start-Process -FilePath $Installer -ArgumentList "/currentuser /S /D=$installDir" -PassThru -Wait
if ($setup.ExitCode -ne 0) { throw "NSIS exited $($setup.ExitCode)." }
$exe = Join-Path $installDir "$name.exe"
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { throw 'Installed EXE missing.' }
$asarHash = (Get-FileHash -LiteralPath (Join-Path $installDir 'resources\app.asar') -Algorithm SHA256).Hash
if ($asarHash -ne $expectedAsar) { throw 'Installed application payload differs from approved build.' }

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
    if ($beta) {
        Invoke-Button '内测与反馈'
        $null = Find-Widget '全功能内测版'
        $null = Find-Widget '连接视觉模型' -Button
        $null = Find-Widget '打开素材处理' -Button
        $null = Find-Widget '前往 GitHub 反馈 ↗' -Button
    } else {
        Invoke-Button '版本与授权'
        $null = Find-Widget '复制申请码' -Button
    }
    [ordered]@{
        operatingSystem = (Get-CimInstance Win32_OperatingSystem).Caption
        architecture = $env:PROCESSOR_ARCHITECTURE
        installerSha256 = $sha256
        appAsarSha256 = $asarHash
        installed = $true
        nativeWindow = $true
        createdLibrary = $true
        importedExampleWith11Shots = $true
        betaCapabilitiesPage = $beta
        batchTagEntry = $beta
        depthVideoEntry = $beta
    } | ConvertTo-Json
} finally {
    if (-not $desktopApp.HasExited) {
        $null = $desktopApp.CloseMainWindow()
        if (-not $desktopApp.WaitForExit(10000)) { $desktopApp.Kill() }
    }
}
