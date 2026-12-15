$DryRun = $true
$nyansatte = Import-Csv .\nyansatte.csv
$tempPW = ConvertTo-SecureString -string "changeThis" -AsPlainText -Force

$report = ""

foreach (
    $ansatt in $nyansatte
) {
    if ((Get-LocalGroup -Name $ansatt.Avdeling -ErrorAction SilentlyContinue).Enabled -eq "True") {
        Write-Output "Finnes allerede`r`n"

        $report += "$(Get-Date -Format "HH:mm:ss") - Finnes allerede`r`n"

        continue
    }
    New-LocalGroup -Name $ansatt.Avdeling -WhatIf:$DryRun
    $report += "$(Get-Date -Format "HH:mm:ss") - Lager ny gruppe`r`n"

    if ((Get-LocalUser -Name $ansatt.Brukernavn -ErrorAction SilentlyContinue).Enabled -eq "True") {
        Write-Output "Finnes allerede`r`n"

        $report += "$(Get-Date -Format "HH:mm:ss") - Finnes allerede`r`n"
        continue
    }
    $user = New-LocalUser -Name $ansatt.Brukernavn -Password $tempPW -FullName $ansatt.Navn -WhatIf:$DryRun
    $report += "$(Get-Date -Format "HH:mm:ss") - Lager ny bruker`r`n"

    Add-LocalGroupMember -Name $ansatt.Avdeling -Member $user -WhatIf:$DryRun
    $report += "$(Get-Date -Format "HH:mm:ss") - Putter bruker i gruppe`r`n"

    New-Item -Path "c:\Bedrift\Brukere\" -ItemType "Directory" -Name $ansatt.avdeling -WhatIf:$DryRun
    $report += "$(Get-Date -Format "HH:mm:ss") - Lager bruker mappe`r`n"

    New-Item -Path "c:\Bedrift\Brukere\$($ansatt.avdeling)" -ItemType "File" -Name "Velkomst.txt" -Value "Velkommen $($ansatt.Navn)! Ditt passord er 'changeThis', endre det så raskt som mulig!!!" -WhatIf:$DryRun
    $report += "$(Get-Date -Format "HH:mm:ss") - Lager Velkomst.txt`r`n"


    
    $report += "`r`n"
    

}  

New-Item -Path "c:\Bedrift\Skript" -ItemType File -Name "OnboardLog.txt" -Value $report
