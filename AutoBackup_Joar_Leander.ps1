$report = ""

Compress-Archive -Path "C:\Bedrift\Brukere" -DestinationPath "C:\Bedrift\Backups\Backup_$(Get-Date -Format "yyyy-MM-dd_HHmm").zip"
$report += "$(Get-Date -Format "HH:mm:ss") - OK - Made backup`r`n"
Write-Output "Made backup"

$backups = Get-ChildItem -Path "C:\Bedrift\Backups\" | Sort-Object CreationTime
$length = $backups.Length



if ($length -cgt 3) {
    for ($i = 0; $i -lt $length - 3; $i++) {
        try {
            $name = ($backups | Select-Object -First 1 -ErrorAction Stop).Name
            $backups = Get-ChildItem -Path "C:\Bedrift\Backups\" -ErrorAction Stop | Sort-Object CreationTime
            Remove-Item "C:\Bedrift\Backups\$name" -ErrorAction Stop
            $report += "$(Get-Date -Format "HH:mm:ss") - OK - Zip fil fjernet: $name`r`n"
            Write-Output "Deleted backup"
        } catch {
            Write-Error "Kunne ikke finne zip fil"
            $report += "$(Get-Date -Format "HH:mm:ss") - FEIL - Kunne ikke finne zip fil`r`n"
        }
        
    }
}

$backups = Get-ChildItem -Path "C:\Bedrift\Backups\" -ErrorAction Stop | Sort-Object CreationTime
foreach ($item in $backups) {
    Write-Output "Backup file: $($item.Name) - size: $($item.Length) bytes`r`n"
    $report += "Backup file: $($item.Name) - size: $($item.Length) bytes`r`n"
}

Add-Content -Path "c:\Bedrift\Skript\BackupLog.txt" -Value $report
