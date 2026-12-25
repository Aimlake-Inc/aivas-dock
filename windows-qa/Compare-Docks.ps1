# Run only in a fresh, interactive Windows test account with Explorer.
# One run per clean snapshot. Keep both applications off the user's real desktop.
[CmdletBinding()]
param(
 [Parameter(Mandatory)][ValidateSet('AIVAS','Muelle')][string]$Product,
 [Parameter(Mandatory)][string]$Folder
)
$ErrorActionPreference = 'Stop'
$names = if ($Product -eq 'AIVAS') {
 @('AIVAS-Dock.exe','AIVAS-Dock.exe','AivasDockWindow','AivasDockVisualWindow','AIVAS Dock')
} else {
 @('muelle.exe','muelle-settings.exe','MuelleWindow','MuelleVisualWindow','Muelle')
}
$exe = (Resolve-Path -LiteralPath (Join-Path $Folder $names[0])).Path
$settings = (Resolve-Path -LiteralPath (Join-Path $Folder $names[1])).Path
if (![Environment]::UserInteractive -or !(Get-Process explorer -ErrorAction SilentlyContinue)) { throw 'Interactive Explorer desktop required.' }
if (Get-Process -Name 'muelle','muelle-settings','AIVAS-Dock','AIVAS-Dock-Settings' -ErrorAction SilentlyContinue) { throw 'Another dock is running.' }
foreach ($name in @('Muelle','AIVAS Dock','WinDock')) {
 foreach ($base in @($env:APPDATA,$env:LOCALAPPDATA)) {
  if (Test-Path -LiteralPath (Join-Path $base $name)) { throw 'Use a fresh Windows test profile.' }
 }
}
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class DockProbe {
 [DllImport("user32.dll",CharSet=CharSet.Unicode)] public static extern IntPtr FindWindow(string cls,string title);
 [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hwnd);
 [StructLayout(LayoutKind.Sequential)] struct Data {public uint size; public IntPtr hwnd; public uint callback,edge; public int left,top,right,bottom; public IntPtr param;}
 [DllImport("shell32.dll")] static extern UIntPtr SHAppBarMessage(uint message, ref Data data);
 public static uint State(){Data d=new Data();d.size=(uint)Marshal.SizeOf(typeof(Data));return SHAppBarMessage(4,ref d).ToUInt32();}
}
'@
function Wait-Condition([scriptblock]$Test,[string]$Reason) {
 $limit=[DateTime]::UtcNow.AddSeconds(30)
 do { if (& $Test) { return }; Start-Sleep -Milliseconds 200 } while ([DateTime]::UtcNow -lt $limit)
 throw $Reason
}
function Test-Visible([string]$ClassName) { [DockProbe]::IsWindowVisible([DockProbe]::FindWindow($ClassName,$null)) }
if (!(Test-Visible 'Shell_TrayWnd')) { throw 'Start with a visible taskbar.' }
$before=[DockProbe]::State()
$report=[ordered]@{Product=$Product; OS=(Get-CimInstance Win32_OperatingSystem).Caption; SHA256=(Get-FileHash -LiteralPath $exe).Hash; Before=$before; Result='FAIL'}
$ui=$null
$dock=$null
try {
 $timer=[Diagnostics.Stopwatch]::StartNew()
 $dock=Start-Process -FilePath $exe -PassThru
 Wait-Condition { !$dock.HasExited -and ([DockProbe]::FindWindow($names[2],$null) -ne [IntPtr]::Zero) -and (Test-Visible $names[3]) } 'Dock failed to appear'
 $report.StartupMs=$timer.ElapsedMilliseconds
 Start-Sleep -Seconds 5
 $dock.Refresh()
 if ($dock.HasExited) { throw 'Dock exited prematurely' }
 $report.WorkingSetMB=[math]::Round($dock.WorkingSet64/1MB,2)
 $ui=if ($Product -eq 'AIVAS') { Start-Process -FilePath $exe -ArgumentList '--settings' -PassThru } else { Start-Process -FilePath $settings -PassThru }
 Wait-Condition { $ui.Refresh(); !$ui.HasExited -and $ui.MainWindowHandle -ne 0 -and $ui.Responding } 'Settings window did not respond'
 $report.SettingsTitle=$ui.MainWindowTitle
 if (!$ui.CloseMainWindow() -or !$ui.WaitForExit(10000)) { throw 'Settings failed to close' }
 $quit=Start-Process -FilePath $exe -ArgumentList '--quit' -PassThru
 if (!$quit.WaitForExit(10000) -or !$dock.WaitForExit(20000)) { throw 'Dock failed to exit' }
 Wait-Condition { (Test-Visible 'Shell_TrayWnd') -and ([DockProbe]::State() -eq $before) } 'Taskbar state was not restored'
 $report.Result='PASS'
} finally {
 if ($ui -and !$ui.HasExited) { [void]$ui.CloseMainWindow() }
 if ($dock -and (!$dock.HasExited -or !(Test-Visible 'Shell_TrayWnd') -or [DockProbe]::State() -ne $before)) {
  $restore=Start-Process -FilePath $exe -ArgumentList '--restore' -PassThru
  [void]$restore.WaitForExit(15000)
 }
 $report.After=[DockProbe]::State()
 $report.TaskbarVisible=Test-Visible 'Shell_TrayWnd'
 $report | ConvertTo-Json | Tee-Object -FilePath (Join-Path $PWD "$Product-smoke.json")
}
