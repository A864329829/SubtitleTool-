Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$configPath = Join-Path $PSScriptRoot "config.txt"

$text = "此为本地大模型制作实现自动化"
$size = "32"
$px = "200"
$py = "150"

if (Test-Path $configPath) {
    $lines = Get-Content $configPath -ErrorAction SilentlyContinue
    if ($lines.Count -ge 1) { $text = $lines[0] }
    if ($lines.Count -ge 2) { $size = $lines[1] }
    if ($lines.Count -ge 3) { $px = $lines[2] }
    if ($lines.Count -ge 4) { $py = $lines[3] }
}

Write-Host "========================================"
Write-Host "        Set Subtitle Content"
Write-Host "========================================"
Write-Host ""
Write-Host "Current text: $text"
Write-Host ""

$newText = Read-Host "Enter subtitle text (enter to keep)"
if ($newText -ne "") { $text = $newText }

Write-Host "Current size: $size"
$newSize = Read-Host "Font size (enter to keep)"
if ($newSize -ne "") { $size = $newSize }

Write-Host "Current X: $px"
$newPx = Read-Host "X position (enter to keep)"
if ($newPx -ne "") { $px = $newPx }

Write-Host "Current Y: $py"
$newPy = Read-Host "Y position (enter to keep)"
if ($newPy -ne "") { $py = $newPy }

$content = "$text`n$size`n$px`n$py"
[System.IO.File]::WriteAllText($configPath, $content, [System.Text.UTF8Encoding]::new($true))

Write-Host ""
Write-Host "Saved! Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
