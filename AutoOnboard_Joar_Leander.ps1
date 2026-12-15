$DryRun = $true
$nyansatte = Import-Csv .\nyansatte.csv
$tempPW = ConvertTo-SecureString -string "changeThis" -AsPlainText -Force

$report = ""


foreach (
    $ansatt in $nyansatte
) {
    if ([string]::IsNullOrWhiteSpace((Get-LocalGroup -Name $ansatt.Avdeling -ErrorAction SilentlyContinue).Name)) {
        New-LocalGroup -Name $ansatt.Avdeling -WhatIf:$DryRun
        $report += "$(Get-Date -Format "HH:mm:ss") - Lager ny gruppe`r`n"
        
    } else {
        Write-Output "Gruppe $($ansatt.Avdeling) finnes allerede`r`n"

        $report += "$(Get-Date -Format "HH:mm:ss") - Gruppe $($ansatt.Avdeling) finnes allerede`r`n"
    }

    if ((Get-LocalUser -Name $ansatt.Brukernavn -ErrorAction SilentlyContinue).Enabled) {
        Write-Output "Bruker $($ansatt.Brukernavn) finnes allerede`r`n"

        $report += "$(Get-Date -Format "HH:mm:ss") - Bruker $($ansatt.Brukernavn) finnes allerede`r`n"
        $report += "`r`n"
        continue
    }

    $user = New-LocalUser -Name $ansatt.Brukernavn -Password $tempPW -FullName $ansatt.Navn -WhatIf:$DryRun
    $report += "$(Get-Date -Format "HH:mm:ss") - Lager ny bruker`r`n"

    Add-LocalGroupMember -Name $ansatt.Avdeling -Member $user -WhatIf:$DryRun
    $report += "$(Get-Date -Format "HH:mm:ss") - Putter bruker i gruppe`r`n"

    if ([string]::IsNullOrWhiteSpace((Get-Item "c:\Bedrift\Brukere\$($ansatt.Brukernavn)" -ErrorAction SilentlyContinue).Name)) {
        New-Item -Path "c:\Bedrift\Brukere\" -ItemType "Directory" -Name $ansatt.Brukernavn -WhatIf:$DryRun
        $report += "$(Get-Date -Format "HH:mm:ss") - Lager bruker mappe`r`n"
    } else {
        Write-Output "Mappe $($ansatt.Brukernavn) finnes allerede`r`n"
        $report += "$(Get-Date -Format "HH:mm:ss") - Mappe $($ansatt.Brukernavn) finnes allerede`r`n"
    }
    
    if ([string]::IsNullOrWhiteSpace((Get-Item "c:\Bedrift\Brukere\$($ansatt.Brukernavn)\Velkomst.txt" -ErrorAction SilentlyContinue).Name)) {
        New-Item -Path "c:\Bedrift\Brukere\$($ansatt.Brukernavn)" -ItemType "File" -Name "Velkomst.txt" -Value "Velkommen $($ansatt.Navn)! Ditt passord er 'changeThis', endre det så raskt som mulig!!!" -WhatIf:$DryRun
        $report += "$(Get-Date -Format "HH:mm:ss") - Lager Velkomst.txt`r`n"
    } else {
        Write-Output "Velkomst.txt i mappe $($ansatt.Brukernavn) finnes allerede`r`n"
        $report += "$(Get-Date -Format "HH:mm:ss") - Velkomst.txt i mappe $($ansatt.Brukernavn) finnes allerede`r`n"
    }


    $report += "`r`n"
    

}

New-Item -Path "c:\Bedrift\Skript" -ItemType File -Name "OnboardLog_$(Get-Date -Format "yyyy-MM-dd_HHmmss").txt" -Value $report
