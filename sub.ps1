Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function Show-Menu {
    Clear-Host
    Write-Host "========================================"
    Write-Host "        Desktop Subtitle Tool"
    Write-Host "========================================"
    Write-Host ""
    Write-Host "  1. Show Default Subtitle"
    Write-Host "  2. Custom Subtitle"
    Write-Host "  3. Close Subtitle"
    Write-Host "  0. Exit"
    Write-Host ""
}

function Start-Subtitle {
    param(
        [string]$Text,
        [int]$Size = 28,
        [int]$X = 100,
        [int]$Y = 100
    )
    
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "Subtitle"
    $form.FormBorderStyle = "None"
    $form.StartPosition = "Manual"
    $form.Location = New-Object System.Drawing.Point($X, $Y)
    $form.TopMost = $true
    $form.BackColor = [System.Drawing.Color]::FromArgb(20, 20, 20)
    $form.Size = New-Object System.Drawing.Size(600, 80)
    
    $label = New-Object System.Windows.Forms.Label
    $label.Text = $Text
    $label.ForeColor = [System.Drawing.Color]::White
    $label.Font = New-Object System.Drawing.Font("Microsoft YaHei", $Size)
    $label.AutoSize = $true
    $label.BackColor = [System.Drawing.Color]::FromArgb(20, 20, 20)
    $label.Location = New-Object System.Drawing.Point(10, 15)
    $form.Controls.Add($label)
    
    $form.Width = [Math]::Max(200, $label.Width + 30)
    $form.Height = $label.Height + 30
    
    $dragging = $false
    $dragX = 0
    $dragY = 0
    
    $form.Add_MouseDown({
        if ($_.Button -eq [System.Windows.Forms.MouseButtons]::Right) {
            $form.Close()
        }
        if ($_.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            $script:dragging = $true
            $script:dragX = $_.X
            $script:dragY = $_.Y
        }
    })
    
    $form.Add_MouseMove({
        if ($script:dragging) {
            $form.Location = New-Object System.Drawing.Point(
                $form.Location.X + $_.X - $script:dragX,
                $form.Location.Y + $_.Y - $script:dragY
            )
        }
    })
    
    $form.Add_MouseUp({
        $script:dragging = $false
    })
    
    [void]$form.ShowDialog()
}

do {
    Show-Menu
    $choice = Read-Host "Select"
    
    switch ($choice) {
        "1" {
            Start-Subtitle -Text "此为本地大模型制作实现自动化" -Size 32 -X 200 -Y 150
        }
        "2" {
            $text = Read-Host "Enter subtitle text"
            if ([string]::IsNullOrEmpty($text)) { $text = "Subtitle" }
            $size = Read-Host "Font size [28]"
            if ([string]::IsNullOrEmpty($size)) { $size = 28 }
            $x = Read-Host "X position [100]"
            if ([string]::IsNullOrEmpty($x)) { $x = 100 }
            $y = Read-Host "Y position [100]"
            if ([string]::IsNullOrEmpty($y)) { $y = 100 }
            Start-Subtitle -Text $text -Size $size -X $x -Y $y
        }
        "3" {
            Get-Process powershell -ErrorAction SilentlyContinue | Stop-Process -Force
            Write-Host "Closed"
            Start-Sleep -Seconds 1
        }
    }
} while ($choice -ne "0")
