function Get-functionApp-variableFunc{
param (
    [Parameter(Mandatory = $true)]
    [string] $ConfigPath
)
Write-Host "ConfigPath: " & $ConfigPath

if (-not (Test-Path -LiteralPath $ConfigPath)) {
    throw "Config file not found: $ConfigPath"
}

$config = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json


.\powershell\Get-FunctionAppSettingValue.ps1
.\powershell\Get-FunctionAppIdentity.ps1

#$env = "Uat"   # Test / Uat / Prod

<#
No     Subscription name           Subscription ID                       Tenant
-----  --------------------------  ------------------------------------  ---------
[1] *  Enterprise Dev/Test         820b6f82-231e-4777-b475-ae2c7e3c7909  Zebra A/S
[2]    ES Flying Tiger DEV         59b84b84-1b18-4011-8dde-6b2090957c81  Zebra A/S
[3]    ES Flying Tiger PROD        2257ea51-7640-4f59-9f2d-4893aca4fb6a  Zebra A/S
[4]    ES Flying Tiger UAT         7f2acdbb-ea66-40a9-8a4e-0025f5d31995  Zebra A/S
[5]    Microsoft Azure Enterprise  d4e4d2e8-4833-4165-9961-1d57137bd781  Zebra A/S
#>

<#
$configUat = @{
    tenantId = "b54d1591-7d75-4215-8260-5a0d9763578e"
    subscriptionId = "7f2acdbb-ea66-40a9-8a4e-0025f5d31995"
    resourceGroupName = "rg-axsalesstreamer-uat-westeur"
    functionAppName = "fa-axstream-uat"
    settingName = "WEBSITE_RUN_FROM_PACKAGE"
}
$configTest = @{
    tenantId = "b54d1591-7d75-4215-8260-5a0d9763578e"
    subscriptionId = "59b84b84-1b18-4011-8dde-6b2090957c81"
    resourceGroupName = "rg-axsalesstreamer-test-westeur"
    functionAppName = "fa-axstream-test"
    settingName = "WEBSITE_RUN_FROM_PACKAGE"
}

$configProd = @{
    tenantId = "b54d1591-7d75-4215-8260-5a0d9763578e"
    subscriptionId = "2257ea51-7640-4f59-9f2d-4893aca4fb6a"
    resourceGroupName = "rg-axsalesstreamer-prod-westeur"
    functionAppName = "fa-axstream-prod"
    settingName = "WEBSITE_RUN_FROM_PACKAGE"
}

if($env -eq "Uat"){
    $config = $configUat
} elseif($env -eq "Test") {
    $config = $configTest
} elseif($env -eq "Prod") {
    $config = $configProd
} else {
    $config = $null
    Write-Host "Not a valid environment provided"
    return
}
#>

# log on to Azure
$account = Connect-AzureSubscription `
    -TenantId $config.tenantId `
    -SubscriptionId $config.subscriptionId `
    -DisableLoginSelector

if ($LASTEXITCODE -ne 0) {
throw "Azure login failed."
}


$app = Get-FunctionAppIdentity `
    -ResourceGroupName $config.resourceGroupName `
    -FunctionAppName $config.functionAppName

Write-Host "Checking Function App:"
Write-Host "Name:       $($app.name)"
Write-Host "RG:         $($app.resourceGroup)"
Write-Host "Location:   $($app.location)"
Write-Host "State:      $($app.state)"
Write-Host "Host name:  $($app.defaultHostName)"
Write-Host "ResourceId: $($app.id)"

$runFromPackage = Get-FunctionAppSettingValue `
    -ResourceGroupName $config.resourceGroupName `
    -FunctionAppName $config.functionAppName `
    -SettingName $config.settingName

Write-Host " "
Write-Host "----"
Write-Host " "

Write-Host "WEBSITE_RUN_FROM_PACKAGE = '$runFromPackage'"
Write-Host " "
Write-Host "----"
Write-Host " "

# Provide a list of variables and values for the function app in json format
$var = az functionapp config appsettings list `
    --resource-group $config.resourceGroupName `
    --name $config.functionAppName `
    --output json

return $var


}



