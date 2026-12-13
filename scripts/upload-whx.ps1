$project = Split-Path -Parent $PSScriptRoot
$root = if ($env:JASZCZURHAL_ROOT) { $env:JASZCZURHAL_ROOT } else {
    Join-Path (Split-Path -Parent $project) 'JaszczurHAL'
}
$forward = [System.Collections.Generic.List[string]]::new()
$literal = $false

for ($i = 0; $i -lt $args.Count; $i++) {
    $item = $args[$i]
    if ($literal -or $item -eq '--') {
        $literal = $true
        $forward.Add($item)
    } elseif ($item -eq '--jaszczurhal-root' -or $item -eq '--picotool') {
        if ($i + 1 -eq $args.Count -or $args[$i + 1] -like '--*') {
            [Console]::Error.WriteLine("error: $item requires a value")
            exit 2
        }
        $i++
        if ($item -eq '--jaszczurhal-root') {
            $root = $args[$i]
        } else {
            $forward.Add("--tool=$($args[$i])")
        }
    } elseif ($item -like '--jaszczurhal-root=*') {
        $root = $item.Substring('--jaszczurhal-root='.Length)
    } elseif ($item -like '--picotool=*') {
        $forward.Add("--tool=$($item.Substring('--picotool='.Length))")
    } else {
        $forward.Add($item)
    }
}

& (Join-Path $root 'scripts/jh.ps1') firmware write "--root=$root" "--project=$project" @forward
exit $LASTEXITCODE
