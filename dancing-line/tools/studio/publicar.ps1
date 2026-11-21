Add-Type @"
using System;
using System.Runtime.InteropServices;
public class P2 {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
"@
Add-Type -AssemblyName System.Windows.Forms
$p = Get-Process RobloxStudioBeta | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
[P2]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero)
[P2]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
[P2]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
Start-Sleep -Milliseconds 600
[System.Windows.Forms.SendKeys]::SendWait("%p")
"sent " + $p.MainWindowTitle
