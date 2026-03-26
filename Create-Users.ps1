$PASSWORD_FOR_USERS = "Password1"
$USER_FIRST_LAST_LIST = Get-Content .\employees.txt | Where-Object { $_.Trim() -ne "" }

$password = ConvertTo-SecureString $PASSWORD_FOR_USERS -AsPlainText -Force
$ouName = "Employees"
$domainDN = ([ADSI]"").distinguishedName.Value
$ouPath = "ou=$ouName,$domainDN"

New-ADOrganizationalUnit -Name $ouName -ProtectedFromAccidentalDeletion $false

foreach ($n in $USER_FIRST_LAST_LIST) {
    $first, $last = $n.Trim().ToLower() -split '\s+'
    $username = "$($first[0])$last"

    Write-Host "Creating user: $username" -ForegroundColor Green

    New-ADUser `
        -AccountPassword $password `
        -GivenName $first `
        -Surname $last `
        -DisplayName "$first $last" `
        -Name $username `
        -EmployeeID $username `
        -PasswordNeverExpires $true `
        -Path $ouPath `
        -Enabled $true
}
