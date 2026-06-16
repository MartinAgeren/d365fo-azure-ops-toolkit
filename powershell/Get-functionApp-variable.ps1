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
az functionapp config appsettings list `
    --resource-group $config.resourceGroupName `
    --name $config.functionAppName `
    --output json






