# ============================================================
#  Earphone Volume Limiter
#  - Limits volume only when earphones / headphones are in use
#  - Laptop speakers are never limited
#  - Runs hidden in the taskbar tray, starts with Windows
#
#  Do not run this file directly - use Start.bat
# ============================================================

# Laptop speakers are recognised by this word in the device name.
$SPEAKER_WORD = "Speaker"

$appDir    = Join-Path $env:APPDATA "EarphoneLimiter"
$installed = Join-Path $appDir "EarphoneLimiter.ps1"
$icoPath   = Join-Path $appDir "headphones.ico"
$vbsPath   = Join-Path $appDir "start.vbs"
$cfgPath   = Join-Path $appDir "settings.json"
$startLnk  = Join-Path ([Environment]::GetFolderPath('Startup')) "Earphone Volume Limiter.lnk"
$deskLnk   = Join-Path ([Environment]::GetFolderPath('Desktop')) "Earphone Volume Limiter.lnk"
$wscript   = Join-Path $env:WINDIR "System32\wscript.exe"
$runKey    = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$runName   = 'EarphoneVolumeLimiter'
$taskName  = 'EarphoneVolumeLimiter'
$approved  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved'

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ---------------- Settings (remembered after restart) ----------------
$cfg = [ordered]@{ Max = 30; Enabled = $true; AutoStart = $true; Night = $false; NightMax = 20; BreakMins = 60; Notify = $true }
if (Test-Path $cfgPath) {
  try { $j = Get-Content -Raw $cfgPath | ConvertFrom-Json; foreach ($k in @($cfg.Keys)) { if ($null -ne $j.$k) { $cfg[$k] = $j.$k } } } catch { }
}
function Save-Cfg { try { [pscustomobject]$cfg | ConvertTo-Json | Set-Content -LiteralPath $cfgPath -Encoding UTF8 } catch { } }

# ---------------- Headphone icon ----------------
function New-HeadphoneBitmap([bool]$on) {
  $c = if ($on) { [System.Drawing.Color]::FromArgb(34, 170, 85) } else { [System.Drawing.Color]::FromArgb(130, 130, 130) }
  $bmp = New-Object System.Drawing.Bitmap 32, 32
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.DrawArc((New-Object System.Drawing.Pen $c, 4), 5, 3, 22, 24, 180, 180)
  $br = New-Object System.Drawing.SolidBrush $c
  $g.FillRectangle($br, 2, 15, 8, 14)
  $g.FillRectangle($br, 22, 15, 8, 14)
  if (-not $on) { $g.DrawLine((New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(220, 50, 50)), 4), 4, 4, 28, 28) }
  $g.Dispose()
  $bmp
}
function Save-Ico($bmp, $path) {
  $ms = New-Object System.IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  $png = $ms.ToArray()
  $w = New-Object System.IO.BinaryWriter ([System.IO.File]::Create($path))
  $w.Write([int16]0); $w.Write([int16]1); $w.Write([int16]1)
  $w.Write([byte]32); $w.Write([byte]32); $w.Write([byte]0); $w.Write([byte]0)
  $w.Write([int16]1); $w.Write([int16]32); $w.Write([int32]$png.Length); $w.Write([int32]22)
  $w.Write($png); $w.Close()
}
function New-Shortcut($lnkPath) {
  $s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnkPath)
  $s.TargetPath = Join-Path $env:WINDIR "System32\wscript.exe"
  $s.Arguments = '"' + $vbsPath + '"'
  $s.WorkingDirectory = $appDir
  $s.IconLocation = $icoPath
  $s.Description = "Earphone Volume Limiter"
  $s.Save()
}

# ---------------- Start with Windows ----------------
# Two ways, so it still starts if one of them is blocked:
#  1) the "Run" entry in the registry (shown in Task Manager > Startup apps)
#  2) a scheduled task that runs 20 seconds after you log in
# Only one copy can run at a time, so the second one just closes.
function Set-AutoStart([bool]$on) {
  # The older version used a Startup-folder shortcut. Replace it.
  if (Test-Path $startLnk) { Remove-Item $startLnk -Force -ErrorAction SilentlyContinue }
  if ($on) {
    try {
      Set-ItemProperty -Path $runKey -Name $runName -Value ('"' + $wscript + '" "' + $vbsPath + '"')
      # If it was switched off in Task Manager > Startup apps, switch it back on
      Remove-ItemProperty -Path "$approved\Run" -Name $runName -ErrorAction SilentlyContinue
      Remove-ItemProperty -Path "$approved\StartupFolder" -Name (Split-Path $startLnk -Leaf) -ErrorAction SilentlyContinue
    } catch { }
    try {
      $act = New-ScheduledTaskAction -Execute $wscript -Argument ('"' + $vbsPath + '"') -WorkingDirectory $appDir
      $trg = New-ScheduledTaskTrigger -AtLogOn -User ([Security.Principal.WindowsIdentity]::GetCurrent().Name)
      $trg.Delay = 'PT20S'
      $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
      Register-ScheduledTask -TaskName $taskName -Action $act -Trigger $trg -Settings $set -Force | Out-Null
    } catch { }
  } else {
    Remove-ItemProperty -Path $runKey -Name $runName -ErrorAction SilentlyContinue
    try { Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction Stop } catch { }
  }
}

# =================== STATUS MODE (Status.bat) ===================
if ($env:EL_MODE -eq 'status') {
  function Show($ok, $text) { if ($ok) { Write-Host "  [OK]      $text" -ForegroundColor Green } else { Write-Host "  [PROBLEM] $text" -ForegroundColor Red } }
  Write-Host ""
  Write-Host "Earphone Volume Limiter - status check"
  Write-Host "--------------------------------------"
  Show (Test-Path $installed) "Installed in $appDir"
  $running = @(Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -like '*EarphoneLimiter.ps1*' -and $_.ProcessId -ne $PID }).Count -gt 0
  Show $running "Running now"
  Show ([bool]$cfg.AutoStart) "'Start with Windows' is ticked in the menu"
  $run = (Get-ItemProperty -Path $runKey -ErrorAction SilentlyContinue).$runName
  Show ([bool]$run) "Startup entry in the registry"
  $ap = (Get-ItemProperty -Path "$approved\Run" -ErrorAction SilentlyContinue).$runName
  Show (-not ($ap -and $ap[0] -ne 2)) "Not switched off in Task Manager > Startup apps"
  $task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
  Show ([bool]$task -and $task.State -ne 'Disabled') "Scheduled task (runs 20 seconds after login)"
  $wsh = $true
  foreach ($k in 'HKCU:\Software\Microsoft\Windows Script Host\Settings', 'HKLM:\Software\Microsoft\Windows Script Host\Settings') {
    $v = (Get-ItemProperty -Path $k -ErrorAction SilentlyContinue).Enabled
    if ($null -ne $v -and "$v" -eq '0') { $wsh = $false }
  }
  Show $wsh "Windows Script Host is allowed (needed to start hidden)"
  Write-Host ""
  Write-Host "If anything says PROBLEM, double-click Start.bat again, then run this check again."
  Write-Host ""
  exit
}

# =================== INSTALL MODE (Start.bat) ===================
if ($env:EL_MODE -ne 'run') {
  try {
    if (-not (Test-Path $appDir)) { New-Item -ItemType Directory -Path $appDir | Out-Null }
    if ($PSCommandPath -and ($PSCommandPath -ne $installed)) {
      Copy-Item -LiteralPath $PSCommandPath -Destination $installed -Force
    }
    $old = Join-Path $appDir "Volume_Limiter.bat"   # remove the older single-file version
    if (Test-Path $old) { Remove-Item $old -Force }
    Save-Ico (New-HeadphoneBitmap $true) $icoPath
    # Hidden launcher: wscript runs PowerShell with NO window at all
    @(
      'Set sh = CreateObject("WScript.Shell")',
      'sh.Environment("Process")("EL_MODE") = "run"',
      ('sh.Run "powershell.exe -STA -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File ""' + $installed + '""", 0, False')
    ) | Set-Content -LiteralPath $vbsPath -Encoding ASCII
    Set-AutoStart ([bool]$cfg.AutoStart)
    New-Shortcut $deskLnk
    Save-Cfg
    # Stop any copy that is already running (so the new one takes over)
    Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object {
      $_.ProcessId -ne $PID -and ($_.CommandLine -like '*EarphoneLimiter.ps1*' -or $_.CommandLine -like '*LiteralPath $env:ELPATH*' -or $_.CommandLine -like '*Volume_Limiter*')
    } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep -Milliseconds 500
  } catch { }
  Start-Process -FilePath (Join-Path $env:WINDIR "System32\wscript.exe") -ArgumentList ('"' + $vbsPath + '"')
  exit
}

# =================== RUN MODE (hidden tray app) ===================
$created = $false
$script:mutex = New-Object System.Threading.Mutex($true, "EarphoneVolumeLimiter_Mutex", [ref]$created)
if (-not $created) { exit }

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
[StructLayout(LayoutKind.Sequential)] public struct PROPERTYKEY { public Guid fmtid; public int pid; }
[StructLayout(LayoutKind.Sequential)] public struct PROPVARIANT { public ushort vt; ushort r1, r2, r3; public IntPtr p; public IntPtr p2; }
[Guid("886d8eeb-8cf2-4446-8d02-cdba1dbdcf99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IPropertyStore {
  int GetCount(out int c); int GetAt(int i, out PROPERTYKEY k);
  int GetValue(ref PROPERTYKEY k, out PROPVARIANT v);
}
[Guid("5CDF2C82-841E-4546-9722-0CF74078229A"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioEndpointVolume {
  int f(); int g(); int h(); int i();
  int SetMasterVolumeLevelScalar(float fLevel, Guid ctx);
  int j();
  int GetMasterVolumeLevelScalar(out float pfLevel);
}
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDevice {
  int Activate(ref Guid id, int clsCtx, IntPtr p, out IAudioEndpointVolume aev);
  int OpenPropertyStore(int access, out IPropertyStore store);
}
[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IMMDeviceEnumerator {
  int f();
  int GetDefaultAudioEndpoint(int dataFlow, int role, out IMMDevice endpoint);
}
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class MMDeviceEnumeratorComObject { }
public class Audio {
  [DllImport("ole32.dll")] static extern int PropVariantClear(ref PROPVARIANT v);
  static IMMDevice Dev() {
    var en = new MMDeviceEnumeratorComObject() as IMMDeviceEnumerator;
    IMMDevice d; Marshal.ThrowExceptionForHR(en.GetDefaultAudioEndpoint(0, 1, out d)); return d;
  }
  static IAudioEndpointVolume Vol() {
    IAudioEndpointVolume v; var id = typeof(IAudioEndpointVolume).GUID;
    Marshal.ThrowExceptionForHR(Dev().Activate(ref id, 23, IntPtr.Zero, out v)); return v;
  }
  public static string DeviceName {
    get {
      IPropertyStore s; Marshal.ThrowExceptionForHR(Dev().OpenPropertyStore(0, out s));
      var k = new PROPERTYKEY { fmtid = new Guid("a45c254e-df1c-4efd-8020-67d146a850e0"), pid = 14 };
      PROPVARIANT pv; Marshal.ThrowExceptionForHR(s.GetValue(ref k, out pv));
      string n = pv.vt == 31 ? Marshal.PtrToStringUni(pv.p) : "";
      PropVariantClear(ref pv); return n;
    }
  }
  public static float Volume {
    get { float v; Marshal.ThrowExceptionForHR(Vol().GetMasterVolumeLevelScalar(out v)); return v; }
    set { Marshal.ThrowExceptionForHR(Vol().SetMasterVolumeLevelScalar(value, Guid.Empty)); }
  }
}
"@

# Keyboard shortcut Ctrl+Alt+H
Add-Type -ReferencedAssemblies System.Windows.Forms -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Windows.Forms;
public class HotKey : NativeWindow {
  [DllImport("user32.dll")] static extern bool RegisterHotKey(IntPtr h, int id, uint mod, uint vk);
  public event EventHandler Pressed;
  public bool Ok;
  public HotKey(uint mod, uint vk) { CreateHandle(new CreateParams()); Ok = RegisterHotKey(Handle, 1, mod, vk); }
  protected override void WndProc(ref Message m) {
    if (m.Msg == 0x0312 && Pressed != null) Pressed(this, EventArgs.Empty);
    base.WndProc(ref m);
  }
}
"@

$script:iconOn  = [System.Drawing.Icon]::FromHandle((New-HeadphoneBitmap $true).GetHicon())
$script:iconOff = [System.Drawing.Icon]::FromHandle((New-HeadphoneBitmap $false).GetHicon())
$script:device = $null
$script:isEarphone = $false
$script:listenSecs = 0

$script:tray = New-Object System.Windows.Forms.NotifyIcon
$script:tray.Visible = $true
function Notify($title, $text) { if ($cfg.Notify) { $script:tray.ShowBalloonTip(2500, $title, $text, 'Info') } }

function Get-Limit {
  $m = [int]$cfg.Max
  if ($cfg.Night) {
    $h = (Get-Date).Hour
    if ($h -ge 22 -or $h -lt 6) { $m = [Math]::Min($m, [int]$cfg.NightMax) }
  }
  $m
}

# ---------------- Menu ----------------
$menu = New-Object System.Windows.Forms.ContextMenuStrip
$script:statusItem = $menu.Items.Add("...")
$script:statusItem.Enabled = $false
[void]$menu.Items.Add("-")
$script:toggleItem = $menu.Items.Add("Limiter ON")
$script:toggleItem.Font = New-Object System.Drawing.Font($script:toggleItem.Font, [System.Drawing.FontStyle]::Bold)

function Add-Choice($parent, $values, $suffix, $key) {
  $items = @()
  foreach ($v in $values) {
    $label = if ($v -eq 0) { "Off" } else { "$v$suffix" }
    $it = New-Object System.Windows.Forms.ToolStripMenuItem $label
    $it.Tag = @($key, $v)
    $it.add_Click({ param($s, $e) $cfg[$s.Tag[0]] = [int]$s.Tag[1]; Save-Cfg; Update-Tray })
    [void]$parent.DropDownItems.Add($it)
    $items += $it
  }
  ,$items
}

$limitMenu = New-Object System.Windows.Forms.ToolStripMenuItem "Max volume"
$script:limitItems = Add-Choice $limitMenu (10, 20, 30, 40, 50, 60, 70, 80, 90, 100) "%" "Max"
[void]$menu.Items.Add($limitMenu)

$nightMenu = New-Object System.Windows.Forms.ToolStripMenuItem "Night mode (10 PM - 6 AM)"
$script:nightOnItem = New-Object System.Windows.Forms.ToolStripMenuItem "Night mode ON"
$script:nightOnItem.add_Click({ $cfg.Night = -not $cfg.Night; Save-Cfg; Update-Tray })
[void]$nightMenu.DropDownItems.Add($script:nightOnItem)
[void]$nightMenu.DropDownItems.Add("-")
$script:nightItems = Add-Choice $nightMenu (10, 15, 20, 25, 30) "% at night" "NightMax"
[void]$menu.Items.Add($nightMenu)

$breakMenu = New-Object System.Windows.Forms.ToolStripMenuItem "Break reminder"
$script:breakItems = Add-Choice $breakMenu (0, 30, 45, 60, 90, 120) " minutes" "BreakMins"
[void]$menu.Items.Add($breakMenu)

[void]$menu.Items.Add("-")
$script:notifyItem = New-Object System.Windows.Forms.ToolStripMenuItem "Show notifications"
$script:notifyItem.add_Click({ $cfg.Notify = -not $cfg.Notify; Save-Cfg; Update-Tray })
[void]$menu.Items.Add($script:notifyItem)

$script:autoItem = New-Object System.Windows.Forms.ToolStripMenuItem "Start with Windows"
$script:autoItem.add_Click({
  $cfg.AutoStart = -not $cfg.AutoStart
  Set-AutoStart ([bool]$cfg.AutoStart)
  Save-Cfg; Update-Tray
})
[void]$menu.Items.Add($script:autoItem)

$soundItem = $menu.Items.Add("Open Sound settings")
$soundItem.add_Click({ Start-Process "ms-settings:sound" })
[void]$menu.Items.Add("-")
$exitItem = $menu.Items.Add("Exit")
$script:tray.ContextMenuStrip = $menu

$menu.add_Opening({
  try {
    $d = [Audio]::DeviceName; $v = [Math]::Round([Audio]::Volume * 100)
    $kind = if ($script:isEarphone) { "Earphones" } else { "Speakers" }
    $script:statusItem.Text = "$kind : $d  |  Volume $v%"
  } catch { $script:statusItem.Text = "No sound device" }
})

function Update-Tray {
  foreach ($it in $script:limitItems) { $it.Checked = ([int]$it.Tag[1] -eq [int]$cfg.Max) }
  foreach ($it in $script:nightItems) { $it.Checked = ([int]$it.Tag[1] -eq [int]$cfg.NightMax) }
  foreach ($it in $script:breakItems) { $it.Checked = ([int]$it.Tag[1] -eq [int]$cfg.BreakMins) }
  $script:nightOnItem.Checked = [bool]$cfg.Night
  $script:notifyItem.Checked = [bool]$cfg.Notify
  $script:autoItem.Checked = [bool]$cfg.AutoStart
  if ($cfg.Enabled) {
    $script:tray.Icon = $script:iconOn
    $script:toggleItem.Text = "Limiter: ON  (click to turn OFF)   Ctrl+Alt+H"
    $t = "Earphone limiter ON - max $(Get-Limit)%"
  } else {
    $script:tray.Icon = $script:iconOff
    $script:toggleItem.Text = "Limiter: OFF  (click to turn ON)   Ctrl+Alt+H"
    $t = "Earphone limiter OFF"
  }
  $script:tray.Text = $t
}

function Toggle-Limiter {
  $cfg.Enabled = -not $cfg.Enabled
  Save-Cfg; Update-Tray   # icon colour shows ON (green) / OFF (grey) - no popup
}

$script:toggleItem.add_Click({ Toggle-Limiter })
$script:tray.add_MouseClick({ param($s, $e) if ($e.Button -eq 'Left') { Toggle-Limiter } })
$script:hotkey = New-Object HotKey 0x4003, 0x48   # Ctrl+Alt+H (no repeat)
$script:hotkey.add_Pressed({ Toggle-Limiter })
$exitItem.add_Click({
  $script:timer.Stop()
  $script:tray.Visible = $false
  $script:tray.Dispose()
  [System.Windows.Forms.Application]::Exit()
})

# Windows 11: show the icon directly on the taskbar (not hidden under ^)
function Pin-TrayIcon {
  try {
    Get-ChildItem 'HKCU:\Control Panel\NotifyIconSettings' -ErrorAction Stop | ForEach-Object {
      $p = Get-ItemProperty $_.PSPath
      if ($p.ExecutablePath -like '*powershell.exe' -and $p.IsPromoted -ne 1) {
        Set-ItemProperty -Path $_.PSPath -Name IsPromoted -Value 1 -Type DWord
      }
    }
  } catch { }
}

# ---------------- Main loop: twice a second ----------------
$script:ticks = 0
$script:lastLimit = Get-Limit
$script:timer = New-Object System.Windows.Forms.Timer
$script:timer.Interval = 500
$script:timer.add_Tick({
  $script:ticks++
  if ($script:ticks -eq 6 -or $script:ticks -eq 40) { Pin-TrayIcon }
  try {
    $dev = [Audio]::DeviceName
    $earphone = -not ($dev -match [regex]::Escape($SPEAKER_WORD))

    # Earphones plugged in / removed
    if ($dev -ne $script:device) {
      if ($null -ne $script:device) {
        if ($earphone) { Notify "Earphones connected" "$dev`nVolume limit: $(if ($cfg.Enabled) { "$(Get-Limit)%" } else { 'OFF' })" }
        else { Notify "Laptop speakers" "No volume limit" }
      }
      $script:device = $dev
      $script:isEarphone = $earphone
      if (-not $earphone) { $script:listenSecs = 0 }
    }

    # Night mode switch-over
    $lim = Get-Limit
    if ($lim -ne $script:lastLimit) { $script:lastLimit = $lim; Update-Tray }

    if ($earphone) {
      # Break reminder
      $script:listenSecs += 0.5
      if ($cfg.BreakMins -gt 0 -and $script:listenSecs -ge ($cfg.BreakMins * 60)) {
        $script:listenSecs = 0
        $script:tray.ShowBalloonTip(6000, "Time for an ear break", "You've used earphones for $($cfg.BreakMins) minutes. Take them off for 5 minutes.", 'Warning')
      }
      # Volume limit
      if ($cfg.Enabled) {
        $l = $lim / 100
        if ([Audio]::Volume -gt ($l + 0.005)) { [Audio]::Volume = $l }
      }
    }
  } catch { }
})

Update-Tray
$script:timer.Start()
[System.Windows.Forms.Application]::Run()
$script:mutex.ReleaseMutex()
