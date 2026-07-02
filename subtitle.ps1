Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$configPath = Join-Path $PSScriptRoot "config.txt"
$defaultText = "此为本地大模型制作实现自动化"
$defaultSize = 32
$defaultX = 200
$defaultY = 150

$text = $defaultText
$size = $defaultSize
$posX = $defaultX
$posY = $defaultY

if (Test-Path $configPath) {
    $lines = Get-Content $configPath
    if ($lines.Count -ge 1) { $text = $lines[0] }
    if ($lines.Count -ge 2) { $size = [int]$lines[1] }
    if ($lines.Count -ge 3) { $posX = [int]$lines[2] }
    if ($lines.Count -ge 4) { $posY = [int]$lines[3] }
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "Subtitle"
$form.FormBorderStyle = "None"
$form.StartPosition = "Manual"
$form.Location = New-Object System.Drawing.Point($posX, $posY)
$form.TopMost = $true
$form.BackColor = [System.Drawing.Color]::FromArgb(20, 20, 20)
$form.Size = New-Object System.Drawing.Size(600, 80)

$label = New-Object System.Windows.Forms.Label
$label.Text = $text
$label.ForeColor = [System.Drawing.Color]::White
$label.Font = New-Object System.Drawing.Font("Microsoft YaHei", $size)
$label.AutoSize = $true
$label.BackColor = [System.Drawing.Color]::FromArgb(20, 20, 20)
$label.Location = New-Object System.Drawing.Point(10, 15)
$form.Controls.Add($label)

$form.Width = [Math]::Max(200, $label.Width + 30)
$form.Height = $label.Height + 30

$script:dragging = $false
$script:mx = 0
$script:my = 0
$script:fx = 0
$script:fy = 0

$form.Add_MouseDown({
    if ($_.Button -eq [System.Windows.Forms.MouseButtons]::Right) {
        $form.Close()
        return
    }
    $pt = New-Object System.Drawing.Point($_.X, $_.Y)
    $sp = $form.PointToScreen($pt)
    $script:mx = $sp.X
    $script:my = $sp.Y
    $script:fx = $form.Location.X
    $script:fy = $form.Location.Y
    $script:dragging = $true
})

$form.Add_MouseMove({
    if (-not $script:dragging) { return }
    $pt = New-Object System.Drawing.Point($_.X, $_.Y)
    $sp = $form.PointToScreen($pt)
    $dx = $sp.X - $script:mx
    $dy = $sp.Y - $script:my
    $nx = $script:fx + $dx
    $ny = $script:fy + $dy
    $form.Location = New-Object System.Drawing.Point($nx, $ny)
})

$form.Add_MouseUp({
    $script:dragging = $false
})

$label.Add_MouseDown({
    if ($_.Button -eq [System.Windows.Forms.MouseButtons]::Right) {
        $form.Close()
        return
    }
    $lx = $label.Location.X
    $ly = $label.Location.Y
    $pt = New-Object System.Drawing.Point(($_.X + $lx), ($_.Y + $ly))
    $sp = $form.PointToScreen($pt)
    $script:mx = $sp.X
    $script:my = $sp.Y
    $script:fx = $form.Location.X
    $script:fy = $form.Location.Y
    $script:dragging = $true
})

$label.Add_MouseMove({
    if (-not $script:dragging) { return }
    $lx = $label.Location.X
    $ly = $label.Location.Y
    $pt = New-Object System.Drawing.Point(($_.X + $lx), ($_.Y + $ly))
    $sp = $form.PointToScreen($pt)
    $dx = $sp.X - $script:mx
    $dy = $sp.Y - $script:my
    $nx = $script:fx + $dx
    $ny = $script:fy + $dy
    $form.Location = New-Object System.Drawing.Point($nx, $ny)
})

$label.Add_MouseUp({
    $script:dragging = $false
})

[void]$form.ShowDialog()
