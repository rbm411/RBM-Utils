<#
.SYNOPSIS
    Shows this computer's public (external) IPv4 address.
.DESCRIPTION
    Asks OpenDNS over DNS first. If that fails (for example, the firewall
    blocks outside DNS servers), it asks api.ipify.org over HTTPS.
    Replaces getexternalip.bat.
.EXAMPLE
    .\Get-ExternalIP.ps1
#>
[CmdletBinding()]
param()

$ip = $null

try {
    $ip = Resolve-DnsName -Name 'myip.opendns.com' -Server 'resolver1.opendns.com' -Type A -DnsOnly -ErrorAction Stop |
        Where-Object { $_.IPAddress } |
        Select-Object -First 1 -ExpandProperty IPAddress
}
catch {
    Write-Verbose "OpenDNS lookup failed: $($_.Exception.Message)"
}

if (-not $ip) {
    try {
        # Windows PowerShell 5.1 may not turn on TLS 1.2 by itself
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $ip = Invoke-RestMethod -Uri 'https://api.ipify.org' -TimeoutSec 10 -ErrorAction Stop
    }
    catch {
        Write-Error "Could not get the external IP address: $($_.Exception.Message)"
        exit 1
    }
}

$ip
