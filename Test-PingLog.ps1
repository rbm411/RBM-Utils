<#
.SYNOPSIS
    Pings an address over and over and logs each time it does not respond.
.DESCRIPTION
    Writes a start line to the log, then one line per failed ping.
    Runs until you press Ctrl+C, unless you set -Count.
    Replaces pingtest.bat.
.PARAMETER Address
    IP address or host name to ping.
.PARAMETER OutputFile
    Log file. New lines are added to the end.
.PARAMETER Delay
    Seconds to wait between pings. Default is 5.
.PARAMETER Count
    Number of pings to send. Default is 0, which means keep going.
.EXAMPLE
    .\Test-PingLog.ps1 8.8.8.8 C:\Temp\ping.log 5
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$Address,

    [Parameter(Mandatory = $true, Position = 1)]
    [ValidateNotNullOrEmpty()]
    [string]$OutputFile,

    [Parameter(Position = 2)]
    [ValidateRange(1, 86400)]
    [int]$Delay = 5,

    [ValidateRange(0, [int]::MaxValue)]
    [int]$Count = 0
)

function Write-Log {
    param([string]$Message)
    $line = '{0:yyyy-MM-dd HH:mm:ss} {1}' -f (Get-Date), $Message
    Add-Content -LiteralPath $OutputFile -Value $line -Encoding UTF8 -ErrorAction Stop
    Write-Host $line
}

$pinger = New-Object System.Net.NetworkInformation.Ping
$timeoutMs = 4000
$sent = 0

try {
    Write-Log "Testing: Address: $Address Delay: $Delay seconds."

    while ($Count -eq 0 -or $sent -lt $Count) {
        if ($sent -gt 0) { Start-Sleep -Seconds $Delay }

        try {
            $result = $pinger.Send($Address, $timeoutMs).Status.ToString()
        }
        catch {
            # Usually means the host name could not be looked up
            $result = $_.Exception.GetBaseException().Message
        }
        $sent++

        if ($result -ne 'Success') {
            Write-Log "Address: $Address Link Not Responding. ($result)"
        }
    }
}
finally {
    $pinger.Dispose()
}
