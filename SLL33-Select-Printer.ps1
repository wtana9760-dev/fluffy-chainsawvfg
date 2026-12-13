param([switch]$DetectOnly)
$ErrorActionPreference = 'Stop'
$queues = @(Get-ChildItem -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers' | ForEach-Object {
    $settings = Get-ItemProperty -LiteralPath $_.PSPath
    if ($settings.Port -match '^USB\d+$' -and ($_.PSChildName -match '^XP[- ]?80' -or $settings.'Printer Driver' -match '^XP[- ]?80')) {
        $_.PSChildName
    }
})
if ($queues.Count -ne 1) { throw "Expected one XP-80 USB print queue. Found: $($queues -join ', ')" }
$printer = $queues[0]
if ($DetectOnly) { $printer; exit 0 }
Add-Type @"
using System.Runtime.InteropServices;
public static class SllPrinter {
    [DllImport("winspool.drv", EntryPoint = "SetDefaultPrinterW", CharSet = CharSet.Unicode, SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool SetDefaultPrinter(string name);
}
"@
if (![SllPrinter]::SetDefaultPrinter($printer)) {
    $code = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
    throw (New-Object ComponentModel.Win32Exception $code)
}
Write-Output "Windows default printer: $printer"
