$proxyVariables = @(
    'HTTP_PROXY',
    'HTTPS_PROXY',
    'ALL_PROXY'
)

$savedVariables = @{}

if ($args.Count -eq 0) {
    throw "Usage: noproxy.ps1 <command> [arguments]"
}

$command = $args[0]
$commandArgs = @($args | Select-Object -Skip 1)

try {
    foreach ($name in $proxyVariables) {
        $savedVariables[$name] = 
            [Environment]::GetEnvironmentVariable($name, 'Process')

        [Environment]::SetEnvironmentVariable($name, $null, 'Process')
    }

    & $command @commandArgs
    $exitCode = $LASTEXITCODE
}
finally {
    foreach ($name in $savedVariables.Keys) {
        [Environment]::SetEnvironmentVariable(
            $name,
            $savedVariables[$name],
            'Process'
        )
    }
}

exit $exitCode