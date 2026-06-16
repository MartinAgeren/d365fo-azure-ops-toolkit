function Connect-AzureSubscription {
    param (
        [Parameter(Mandatory = $true)]
        [string] $TenantId,

        [Parameter(Mandatory = $true)]
        [string] $SubscriptionId,

        [switch] $DisableLoginSelector
    )

    if ($DisableLoginSelector) {
        az config set core.login_experience_v2=off | Out-Null
    }

    az login --tenant $TenantId | Out-Null

    if ($LASTEXITCODE -ne 0) {
        throw "Azure login failed for tenant '$TenantId'."
    }

    az account set --subscription $SubscriptionId

    if ($LASTEXITCODE -ne 0) {
        throw "Could not set active Azure subscription to '$SubscriptionId'."
    }

    $account = az account show --output json | ConvertFrom-Json

    if ($account.id -ne $SubscriptionId) {
        throw "Wrong active subscription. Expected '$SubscriptionId', actual '$($account.id)'."
    }

    Write-Host "Azure login OK"
    Write-Host "Tenant:       $($account.tenantId)"
    Write-Host "Subscription: $($account.name) [$($account.id)]"

    return $account
}