Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms

$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } elseif ($MyInvocation.MyCommand.Path) { Split-Path -Parent $MyInvocation.MyCommand.Path } else { (Get-Location).Path }
$ConfigPath = Join-Path $ScriptDir "config.json"

$Themes = @{
    "Cyber Blue"    = @{ Primary = "#38BDF8"; Secondary = "#818CF8"; Glow = "#38BDF8"; PillBg = "#1A38BDF8" }
    "Purple Aura"   = @{ Primary = "#C084FC"; Secondary = "#F472B6"; Glow = "#C084FC"; PillBg = "#1AC084FC" }
    "Emerald Focus" = @{ Primary = "#34D399"; Secondary = "#2DD4BF"; Glow = "#34D399"; PillBg = "#1A34D399" }
    "Amber Flame"   = @{ Primary = "#FBBF24"; Secondary = "#FB7185"; Glow = "#FBBF24"; PillBg = "#1AFBBF24" }
}

$DefaultConfig = [ordered]@{
    title        = "Exam Countdown"
    targetDate   = "2027-02-17"
    left         = $null
    top          = $null
    alwaysOnTop  = $false
    theme        = "Cyber Blue"
}

function Load-Config {
    if (Test-Path $ConfigPath) {
        try {
            $loaded = Get-Content $ConfigPath -Raw | ConvertFrom-Json
            foreach ($key in $DefaultConfig.Keys) {
                if ($null -eq $loaded.$key) {
                    $loaded | Add-Member -NotePropertyName $key -NotePropertyValue $DefaultConfig[$key] -Force
                }
            }
            return $loaded
        } catch {
            return [PSCustomObject]$DefaultConfig
        }
    }
    return [PSCustomObject]$DefaultConfig
}

function Save-Config($cfg) {
    $cfg | ConvertTo-Json | Set-Content -Path $ConfigPath -Encoding UTF8
}

$Config = Load-Config
Save-Config $Config

[xml]$Xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Exam Countdown"
        Width="296"
        SizeToContent="Height"
        WindowStyle="None"
        AllowsTransparency="True"
        Background="Transparent"
        ShowInTaskbar="False"
        ResizeMode="NoResize">
    <Border x:Name="OuterShadow" Margin="14" CornerRadius="22">
        <Border.Effect>
            <DropShadowEffect BlurRadius="24" ShadowDepth="6" Direction="270" Opacity="0.65" Color="#000000"/>
        </Border.Effect>
        <Border x:Name="CardBorder"
                CornerRadius="22"
                BorderThickness="1.2"
                ClipToBounds="True">
            <Border.Background>
                <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
                    <GradientStop Color="#EE0B1120" Offset="0"/>
                    <GradientStop Color="#EE151E34" Offset="0.55"/>
                    <GradientStop Color="#EE0D1526" Offset="1"/>
                </LinearGradientBrush>
            </Border.Background>
            <Border.BorderBrush>
                <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
                    <GradientStop x:Name="BorderStop1" Color="#6638BDF8" Offset="0"/>
                    <GradientStop Color="#22FFFFFF" Offset="0.5"/>
                    <GradientStop x:Name="BorderStop2" Color="#55818CF8" Offset="1"/>
                </LinearGradientBrush>
            </Border.BorderBrush>

            <Grid>
                <!-- Ambient corner glow -->
                <Ellipse x:Name="AmbientGlow"
                         Width="150" Height="150"
                         HorizontalAlignment="Right"
                         VerticalAlignment="Top"
                         Margin="0,-55,-45,0"
                         Opacity="0.18"
                         IsHitTestVisible="False">
                    <Ellipse.Fill>
                        <RadialGradientBrush>
                            <GradientStop x:Name="GlowColor" Color="#38BDF8" Offset="0"/>
                            <GradientStop Color="#0038BDF8" Offset="1"/>
                        </RadialGradientBrush>
                    </Ellipse.Fill>
                </Ellipse>

                <StackPanel Margin="20,18,20,18">
                    <!-- Top row: Title + Date pill -->
                    <Grid Margin="0,0,0,10">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Ellipse x:Name="LiveDot" Width="7" Height="7" Fill="#38BDF8" Margin="0,0,7,0" VerticalAlignment="Center"/>
                            <TextBlock x:Name="TitleText"
                                       Text="EXAM COUNTDOWN"
                                       FontFamily="Segoe UI"
                                       FontSize="10.5"
                                       FontWeight="Bold"
                                       Foreground="#94A3B8"/>
                        </StackPanel>

                        <Border x:Name="DatePill"
                                HorizontalAlignment="Right"
                                CornerRadius="10"
                                Padding="8,3,8,3"
                                Background="#1A38BDF8">
                            <TextBlock x:Name="DateBadge"
                                       Text="Feb 17, 2027"
                                       FontFamily="Segoe UI"
                                       FontSize="10.5"
                                       FontWeight="SemiBold"
                                       Foreground="#BAE6FD"/>
                        </Border>
                    </Grid>

                    <!-- Center: Big gradient number + ring -->
                    <Grid Margin="0,0,0,10">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <TextBlock x:Name="DaysNumber"
                                       Text="78"
                                       FontFamily="Segoe UI"
                                       FontSize="58"
                                       FontWeight="Bold"
                                       LineHeight="58"
                                       Margin="0,-4,0,0">
                                <TextBlock.Foreground>
                                    <LinearGradientBrush StartPoint="0,0" EndPoint="0,1">
                                        <GradientStop Color="#FFFFFF" Offset="0"/>
                                        <GradientStop x:Name="NumGradBottom" Color="#93C5FD" Offset="1"/>
                                    </LinearGradientBrush>
                                </TextBlock.Foreground>
                            </TextBlock>

                            <StackPanel VerticalAlignment="Center" Margin="12,4,0,0">
                                <TextBlock x:Name="DaysLabel"
                                           Text="DAYS LEFT"
                                           FontFamily="Segoe UI"
                                           FontSize="13.5"
                                           FontWeight="Bold"
                                           Foreground="#38BDF8"/>
                                <TextBlock x:Name="SubStatus"
                                           Text="Today: Dec 1"
                                           FontFamily="Segoe UI"
                                           FontSize="11"
                                           Foreground="#94A3B8"
                                           Margin="0,2,0,0"/>
                            </StackPanel>
                        </StackPanel>

                        <!-- Mini circular progress ring -->
                        <Grid Width="48" Height="48" HorizontalAlignment="Right" VerticalAlignment="Center">
                            <Ellipse Stroke="#1E293B" StrokeThickness="4.5"/>
                            <Path x:Name="ProgressArc" StrokeThickness="4.5" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Stroke="#38BDF8"/>
                            <TextBlock x:Name="PctText"
                                       Text="13%"
                                       FontFamily="Segoe UI"
                                       FontSize="10"
                                       FontWeight="Bold"
                                       Foreground="#CBD5E1"
                                       HorizontalAlignment="Center"
                                       VerticalAlignment="Center"/>
                        </Grid>
                    </Grid>

                    <!-- Bottom progress bar -->
                    <Border Height="5" CornerRadius="2.5" Background="#1E293B" ClipToBounds="True">
                        <Border x:Name="AccentBar" HorizontalAlignment="Left" Width="40" CornerRadius="2.5">
                            <Border.Background>
                                <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                                    <GradientStop x:Name="BarStop1" Color="#38BDF8" Offset="0"/>
                                    <GradientStop x:Name="BarStop2" Color="#818CF8" Offset="1"/>
                                </LinearGradientBrush>
                            </Border.Background>
                        </Border>
                    </Border>
                </StackPanel>
            </Grid>
        </Border>
    </Border>
</Window>
"@

$Reader = New-Object System.Xml.XmlNodeReader $Xaml
$Window = [Windows.Markup.XamlReader]::Load($Reader)

$TitleText     = $Window.FindName("TitleText")
$DateBadge     = $Window.FindName("DateBadge")
$DatePill      = $Window.FindName("DatePill")
$LiveDot       = $Window.FindName("LiveDot")
$DaysNumber    = $Window.FindName("DaysNumber")
$DaysLabel     = $Window.FindName("DaysLabel")
$SubStatus     = $Window.FindName("SubStatus")
$AccentBar     = $Window.FindName("AccentBar")
$ProgressArc   = $Window.FindName("ProgressArc")
$PctText       = $Window.FindName("PctText")
$BorderStop1   = $Window.FindName("BorderStop1")
$BorderStop2   = $Window.FindName("BorderStop2")
$GlowColor     = $Window.FindName("GlowColor")
$NumGradBottom = $Window.FindName("NumGradBottom")
$BarStop1      = $Window.FindName("BarStop1")
$BarStop2      = $Window.FindName("BarStop2")

$Converter = [System.Windows.Media.BrushConverter]::new()

function Apply-Theme($themeName) {
    if (-not $Themes.ContainsKey($themeName)) { $themeName = "Cyber Blue" }
    $t = $Themes[$themeName]
    $cPrimary   = [System.Windows.Media.ColorConverter]::ConvertFromString($t.Primary)
    $cSecondary = [System.Windows.Media.ColorConverter]::ConvertFromString($t.Secondary)

    $LiveDot.Fill            = $Converter.ConvertFromString($t.Primary)
    $DatePill.Background     = $Converter.ConvertFromString($t.PillBg)
    $DateBadge.Foreground    = $Converter.ConvertFromString($t.Primary)
    $DaysLabel.Foreground    = $Converter.ConvertFromString($t.Primary)
    $ProgressArc.Stroke      = $Converter.ConvertFromString($t.Primary)
    $GlowColor.Color         = $cPrimary
    $NumGradBottom.Color     = $cPrimary
    $BarStop1.Color          = $cPrimary
    $BarStop2.Color          = $cSecondary

    $cB1 = $cPrimary;   $cB1.A = 110
    $cB2 = $cSecondary; $cB2.A = 90
    $BorderStop1.Color = $cB1
    $BorderStop2.Color = $cB2
}

function Update-Arc($fraction) {
    $clamped = [Math]::Max(0.02, [Math]::Min(0.999, $fraction))
    $angle = $clamped * 360.0
    $rad = ($angle - 90.0) * [Math]::PI / 180.0
    $cx = 24.0; $cy = 24.0; $r = 19.5
    $startX = $cx
    $startY = $cy - $r
    $endX = $cx + $r * [Math]::Cos($rad)
    $endY = $cy + $r * [Math]::Sin($rad)
    $largeArc = if ($angle -gt 180.0) { 1 } else { 0 }
    $geomStr = [string]::Format(
        [System.Globalization.CultureInfo]::InvariantCulture,
        "M {0:F2},{1:F2} A {2:F2},{2:F2} 0 {3} 1 {4:F2},{5:F2}",
        $startX, $startY, $r, $largeArc, $endX, $endY
    )
    $ProgressArc.Data = [System.Windows.Media.Geometry]::Parse($geomStr)
}

if ($null -ne $Config.left -and $null -ne $Config.top) {
    $Window.Left = [double]$Config.left
    $Window.Top  = [double]$Config.top
} else {
    $WorkArea = [System.Windows.SystemParameters]::WorkArea
    $Window.Left = $WorkArea.Right - 312
    $Window.Top  = $WorkArea.Top + 24
}

$Window.Topmost = [bool]$Config.alwaysOnTop

function Update-Countdown {
    try {
        $target = [datetime]::ParseExact($Config.targetDate, "yyyy-MM-dd", $null).Date
    } catch {
        $target = [datetime]::new(2027, 2, 17)
    }

    $now = [datetime]::Now
    $today = $now.Date
    $daysLeft = ($target - $today).Days
    $hoursLeftToday = 23 - $now.Hour
    $minsLeftToday  = 59 - $now.Minute

    $TitleText.Text = $Config.title.ToUpper()
    $DateBadge.Text = $target.ToString("MMM d, yyyy")

    if ($daysLeft -gt 1) {
        $DaysNumber.Text = "$daysLeft"
        $DaysLabel.Text = "DAYS LEFT"
        $SubStatus.Text = "$($today.ToString('ddd, MMM d')) • ${hoursLeftToday}h ${minsLeftToday}m"
    } elseif ($daysLeft -eq 1) {
        $DaysNumber.Text = "1"
        $DaysLabel.Text = "DAY LEFT"
        $SubStatus.Text = "Tomorrow! • ${hoursLeftToday}h ${minsLeftToday}m"
    } elseif ($daysLeft -eq 0) {
        $DaysNumber.Text = "0"
        $DaysLabel.Text = "EXAM DAY!"
        $SubStatus.Text = "You got this!"
    } else {
        $DaysNumber.Text = "$([Math]::Abs($daysLeft))"
        $DaysLabel.Text = "DAYS AGO"
        $SubStatus.Text = "Exam started"
    }

    # Progress against a 90-day sprint window
    $pct = [Math]::Max(0.05, [Math]::Min(1.0, (90.0 - [Math]::Max(0, $daysLeft)) / 90.0))
    $AccentBar.Width = [Math]::Round(228 * $pct)
    $PctText.Text = "$([Math]::Round($pct * 100))%"
    Update-Arc $pct
}

# Drag to move and save position
$Window.Add_MouseLeftButtonDown({
    $Window.DragMove()
    $Config.left = [Math]::Round($Window.Left)
    $Config.top  = [Math]::Round($Window.Top)
    Save-Config $Config
})

# Context menu
$ContextMenu = New-Object System.Windows.Controls.ContextMenu

$ThemeMenu = New-Object System.Windows.Controls.MenuItem
$ThemeMenu.Header = "Theme"
foreach ($name in @("Cyber Blue", "Purple Aura", "Emerald Focus", "Amber Flame")) {
    $item = New-Object System.Windows.Controls.MenuItem
    $item.Header = $name
    $item.IsCheckable = $true
    $item.IsChecked = ($Config.theme -eq $name)
    $item.Tag = $name
    $item.Add_Click({
        param($sender, $e)
        $chosen = $sender.Tag
        $Config.theme = $chosen
        foreach ($sub in $ThemeMenu.Items) { $sub.IsChecked = ($sub.Tag -eq $chosen) }
        Apply-Theme $chosen
        Save-Config $Config
    })
    $ThemeMenu.Items.Add($item) | Out-Null
}

$PinItem = New-Object System.Windows.Controls.MenuItem
$PinItem.Header = "Always on Top"
$PinItem.IsCheckable = $true
$PinItem.IsChecked = [bool]$Config.alwaysOnTop
$PinItem.Add_Click({
    $Config.alwaysOnTop = $PinItem.IsChecked
    $Window.Topmost = $Config.alwaysOnTop
    Save-Config $Config
})

$StartupFolder = [Environment]::GetFolderPath("Startup")
$StartupShortcutPath = if ($StartupFolder) { Join-Path $StartupFolder "ExamCountdownWidget.lnk" } else { $null }
$StartupItem = New-Object System.Windows.Controls.MenuItem
$StartupItem.Header = "Start with Windows"
$StartupItem.IsCheckable = $true
$StartupItem.IsChecked = ($StartupShortcutPath -and (Test-Path $StartupShortcutPath))
$StartupItem.Add_Click({
    if (-not $StartupShortcutPath) { return }
    if ($StartupItem.IsChecked) {
        $wsh = New-Object -ComObject WScript.Shell
        $sc = $wsh.CreateShortcut($StartupShortcutPath)
        $sc.TargetPath = "wscript.exe"
        $sc.Arguments = "`"$(Join-Path $ScriptDir 'Launch Exam Countdown.vbs')`""
        $sc.WorkingDirectory = $ScriptDir
        $sc.Save()
    } else {
        if (Test-Path $StartupShortcutPath) {
            Remove-Item $StartupShortcutPath -Force
        }
    }
})

$ResetPosItem = New-Object System.Windows.Controls.MenuItem
$ResetPosItem.Header = "Reset Position"
$ResetPosItem.Add_Click({
    $WorkArea = [System.Windows.SystemParameters]::WorkArea
    $Window.Left = $WorkArea.Right - 312
    $Window.Top  = $WorkArea.Top + 24
    $Config.left = [Math]::Round($Window.Left)
    $Config.top  = [Math]::Round($Window.Top)
    Save-Config $Config
})

$CloseItem = New-Object System.Windows.Controls.MenuItem
$CloseItem.Header = "Close Widget"
$CloseItem.Add_Click({
    $Window.Close()
})

$ContextMenu.Items.Add($ThemeMenu)    | Out-Null
$ContextMenu.Items.Add($PinItem)      | Out-Null
$ContextMenu.Items.Add($StartupItem)  | Out-Null
$ContextMenu.Items.Add($ResetPosItem) | Out-Null
$ContextMenu.Items.Add((New-Object System.Windows.Controls.Separator)) | Out-Null
$ContextMenu.Items.Add($CloseItem)    | Out-Null
$Window.ContextMenu = $ContextMenu

$Timer = New-Object System.Windows.Threading.DispatcherTimer
$Timer.Interval = [TimeSpan]::FromSeconds(30)
$Timer.Add_Tick({ Update-Countdown })
$Timer.Start()

Apply-Theme $Config.theme
Update-Countdown
$Window.ShowDialog() | Out-Null
